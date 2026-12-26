#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Offline MT6853 inventory, dependency, init, overlay and VINTF checks."""

import argparse
from collections import Counter
from functools import lru_cache
import os
from pathlib import Path
import re
import shlex
import struct
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def check(condition, message):
    if not condition:
        raise SystemExit(str(message))


def lines(path):
    for raw in Path(path).read_text().splitlines():
        line = raw.partition('#')[0].strip()
        if line:
            yield line


def unique(values, what):
    duplicates = [key for key, n in Counter(values).items() if n > 1]
    check(not duplicates, f'Duplicate {what}: {duplicates}')


def inventory(dump):
    files = {}
    for line in lines('proprietary-files.txt'):
        paths, *flags = line.split(';')
        source, *dest = paths.split(':')
        name = dest[0] if dest else source
        check(name not in files, f'Duplicate path: {name}')
        files[name] = flags
        if dump:
            path = dump / source
            check(path.is_file() and not path.is_symlink(), f'Invalid stock file: {source}')
            for flag in flags:
                if flag.startswith('SYMLINK='):
                    link = dump / flag[8:]
                    target = link.readlink()
                    actual = dump / target.relative_to('/') if target.is_absolute() else link.parent / target
                    check(actual.resolve() == path.resolve(), f'Wrong symlink: {link}')
    if dump:
        module_dir = dump / 'vendor/lib/modules'
        modules = list(lines('kernel-modules/modules.load'))
        check(modules == list(lines(module_dir / 'modules.load')), 'Stock module list drift')
        for name in modules:
            check(f'vendor/lib/modules/{name}' in files, name)
            check(b'vermagic=4.14.186-27095505 SMP preempt mod_unload modversions aarch64\0'
                  in (module_dir / name).read_bytes(), f'Wrong vermagic: {name}')
        for entry in lines(dump / 'vendor/etc/sensors/hals.conf'):
            check(entry.removeprefix('/system/') in files, f'Missing sub-HAL: {entry}')
    for lib in lines('configs/public.libraries.txt'):
        for abi in ('lib', 'lib64'):
            check(f'vendor/{abi}/{lib}' in files, f'Missing public library: {lib}')
    return files


def check_boot(images, host):
    """Repack stock payloads with this tree's arguments, including recovery DTBO."""
    board = Path('BoardConfig.mk').read_text()
    values = dict(re.findall(r'^(BOARD_\w+) := (.+)$', board, re.M))
    flags = re.findall(r'^BOARD_MKBOOTIMG_ARGS \+= (.+)$',
                       board + Path('boot-offsets.mk').read_text(), re.M)
    args = shlex.split(' '.join(flags).replace('$(BOARD_BOOT_HEADER_VERSION)',
                                              values['BOARD_BOOT_HEADER_VERSION']))
    base = next(lines('boot-offsets.mk')).split(':=')[1].strip()
    args.extend(['--base', base, '--pagesize', values['BOARD_KERNEL_PAGESIZE'],
                 '--cmdline', values['BOARD_KERNEL_CMDLINE'], '--dtb', 'prebuilt/mt6853.dtb'])
    sizes = dict(line.split(' := ') for line in lines('partition-sizes.mk'))
    with tempfile.TemporaryDirectory() as tmp:
        kernel, ramdisk, out = [Path(tmp) / n for n in ('kernel', 'ramdisk', 'image')]
        for name in ('boot', 'recovery'):
            data = (images / (name + '.img')).read_bytes()
            check(len(data) == int(sizes[f'BOARD_{name.upper()}IMAGE_PARTITION_SIZE']), name)
            check(data[:8] == b'ANDROID!' and struct.unpack_from('<I', data, 40)[0] == 2, name)
            ksize, _, rsize, _, _, _, _, page = struct.unpack_from('<8I', data, 8)
            start = page + (ksize + page - 1) // page * page
            kernel.write_bytes(data[page:page + ksize])
            ramdisk.write_bytes(data[start:start + rsize])
            extra = ['--recovery_dtbo', 'prebuilt/dtbo.img'] if name == 'recovery' else []
            # Reproduce the reference OS field for comparison only. The ROM build
            # sets the target platform version and security patch itself.
            subprocess.run([host / 'mkbootimg', *args, *extra, '--kernel', kernel,
                            '--ramdisk', ramdisk, '--os_version', '12.0.0',
                            '--os_patch_level', '2025-02', '--output', out], check=True)
            check(data.startswith(out.read_bytes()), f'{name} header or payload mismatch')
    print('Stock boot and recovery headers, kernel, ramdisks, DTB and recovery DTBO OK')


def check_init(files, host):
    props = dict(line.split('=', 1) for line in lines('vendor.prop'))
    services, starts = [], set()
    for path in Path('rootdir').rglob('*.rc'):
        if path.name.startswith('ueventd'):
            for line in lines(path):
                parts = line.split()
                if parts[0] == 'firmware_directories':
                    continue
                check(len(parts) == (5 if parts[0].startswith('/sys/') else 4), line)
                check(re.fullmatch('0[0-7]{3}', parts[-3]), line)
            continue
        if host:
            subprocess.run([host / 'host_init_verifier', path], check=True)
        for line in lines(path):
            cmd, *args = line.split()
            if cmd == 'service':
                services.append(args[0])
                check(args[1].lstrip('/') in files, f'{path}: {line}')
            elif cmd == 'import':
                if args[0] == '/init.recovery.samsung.rc' and path.name == 'init.recovery.mt6853.rc':
                    check(Path('rootdir/init.recovery.samsung.rc').is_file(), line)
                    continue
                check(args[0].startswith('/vendor/etc/init/hw/') and
                      (Path('rootdir') / Path(args[0]).name).is_file(), line)
            elif cmd == 'insmod':
                module = re.sub(r'\$\{(.*?)\}', lambda m: props[m[1]], args[0])
                check(module.lstrip('/') in files, module)
            elif cmd in ('start', 'exec_start', 'restart', 'stop'):
                starts.add(args[0])
    unique(services, 'init services')
    unknown = starts - set(services) - {'adbd', 'audioserver', 'surfaceflinger'}
    check(not unknown, f'Unknown init services: {unknown}')
    partitions = set()
    for line in lines('rootdir/fstab.mt6853'):
        source, mount, fs, options, flags = line.split()
        check(',,' not in line, line)
        if 'logical' in flags:
            check(mount == '/' + source and fs == 'ext4' and 'first_stage_mount' in flags, line)
            partitions.add(source)
        if mount.startswith('/mnt/vendor/') or mount == '/efs':
            check('formattable' not in flags, line)
    check(partitions == {'system', 'product', 'odm', 'vendor'}, partitions)
    print(f'{len(services)} services; imports, executables, module paths and fstab OK')


def check_xml(host, sources):
    xmls = list(Path('.').glob('configs/**/*.xml')) + list(Path('.').glob('overlay*/**/*.xml'))
    for path in xmls:
        doc = ET.parse(path)
        if sources and path.parts[0].startswith('overlay') and path.name == 'config.xml':
            base = sources.joinpath(*path.parts[1:])
            names = {(x.tag, x.get('name')) for x in ET.parse(base).getroot()}
            for res in doc.getroot():
                check((res.tag, res.get('name')) in names, f'{path}: {res.attrib}')
        for node in doc.iter():
            if node.tag.lower().endswith('include') and 'href' in node.attrib:
                check((path.parent / node.get('href')).is_file(), f'{path}: {node.attrib}')
    if host:
        with tempfile.TemporaryDirectory() as temp:
            for i, res in enumerate(Path('.').glob('overlay*/**/res/values')):
                subprocess.run([host / 'aapt2', 'compile', '--dir', res.parent,
                                '-o', Path(temp) / f'{i}.zip'], check=True)
            for name in ('manifest', 'framework_matrix', 'compatibility_matrix'):
                inputs = 'configs/vintf/' + name + '.xml'
                subprocess.run([host / 'assemble_vintf', '-i', inputs, '-o', Path(temp) / name], check=True)
    print(f'{len(xmls)} XML documents OK')


def check_matrices(host, dump, matrices):
    """Check device declarations against LOS FCMs, using stock framework providers."""
    import shutil

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        system = root / 'system/etc/vintf'
        vendor = root / 'vendor/etc/vintf'
        system.mkdir(parents=True)
        vendor.mkdir(parents=True)
        stock = dump / 'system/etc/vintf'
        shutil.copyfile(stock / 'manifest.xml', system / 'manifest.xml')
        shutil.copytree(stock / 'manifest', system / 'manifest')
        for level in ('5', '6', '7', '8', '202404', '202504'):
            shutil.copy(matrices / f'compatibility_matrix.{level}.xml', system)
        for name, dest in [('manifest', vendor / 'manifest.xml'),
                           ('compatibility_matrix', vendor / 'compatibility_matrix.xml'),
                           ('framework_matrix', system / 'compatibility_matrix.device.xml')]:
            env = dict(os.environ, BOARD_SEPOLICY_VERS='202404.0') if name == 'manifest' else os.environ
            if name == 'framework_matrix':
                env = dict(os.environ, PLATFORM_SEPOLICY_VERSION='202404.0', POLICYVERS='30')
            subprocess.run([host / 'assemble_vintf', '-i', f'configs/vintf/{name}.xml',
                            '-o', dest], env=env, check=True)
        args = [host / 'checkvintf', '--check-compat', '--property', 'ro.product.first_api_level=30']
        for part in ('apex', 'product'):
            (root / part).mkdir()
        for part in ('system', 'vendor', 'product', 'apex', 'odm', 'system_ext'):
            path = {'odm': dump / 'odm', 'system_ext': dump / 'system/system_ext'}.get(part, root / part)
            args.extend(['--dirmap', f'/{part}:{path}'])
        subprocess.run(args, stdout=subprocess.DEVNULL, check=True)
        print('checkvintf: LOS framework matrices + stock framework providers OK (no kernel/APEX)')


@lru_cache(maxsize=None)
def dynamic(path):
    data = subprocess.check_output(['readelf', '-W', '-d', '--dyn-syms', path], text=True, errors='replace')
    exports, imports = set(), set()
    for line in data.splitlines():
        fields = line.split()
        if len(fields) < 8 or fields[4] not in ('GLOBAL', 'WEAK'):
            continue
        name = fields[7].split('@')[0]
        if fields[6] != 'UND':
            exports.add(name)
        elif fields[4] == 'GLOBAL':
            imports.add(name)
    if path.suffix == '.so':
        check(re.findall(r'\(SONAME\).*?\[(.*?)\]', data) == [path.name], f'Wrong SONAME: {path}')
    return re.findall(r'\(NEEDED\).*?\[(.*?)\]', data), exports, imports


def check_elf(files, dump, vndk, shim):
    libs, binaries = {}, {}
    check(shim and shim.is_file(), 'Supply the built 32-bit --shim liba32x_syna.so')
    check(shim.read_bytes()[:5] == b'\x7fELF\x01', 'Shim must be ELF32')
    libs[1, shim.name] = shim
    binaries[shim] = 1
    for arch, bits in [('arm', 1), ('arm64', 2)]:
        for path in vndk.glob(f'arch-{arch}-*/shared/*/*.so'):
            libs[bits, path.name] = path
    for name in files:
        if not name.endswith('.so') and not name.startswith('vendor/bin/'):
            continue
        path = dump / name
        with path.open('rb') as f:
            header = f.read(5)
        if header[:4] != b'\x7fELF' and not name.endswith('.so'):
            continue
        check(header[:4] == b'\x7fELF', path)
        bits = header[4]
        binaries[path] = bits
        if name.endswith('.so'):
            check(bits == (2 if '/lib64/' in name else 1), path)
            libs[bits, path.name] = path
            for flag in files[name]:
                if flag.startswith('SYMLINK='):
                    libs[bits, Path(flag[8:]).name] = path
    missing, unresolved, frozen = [], [], set()
    for path, bits in binaries.items():
        needed, _, imports = dynamic(path)
        remaining = imports.copy()
        for lib in needed:
            dep = libs.get((bits, lib))
            if not dep:
                missing.append((path.name, lib))
                continue
            if dep.parent.name in ('vndk-core', 'vndk-sp'):
                frozen.add(lib)
            remaining -= dynamic(dep)[1]
        if remaining:
            unresolved.append((path.name, len(remaining), sorted(remaining)[:2]))
    check(not missing, f'Missing DT_NEEDED: {missing}')
    expected = set(lines('configs/vndk31.txt'))
    check(frozen == expected, f'VNDK list drift: {frozen ^ expected}')
    print(f'{len(binaries)} ELFs: all direct DT_NEEDED resolved; {len(frozen)} frozen libraries')
    check(not unresolved, f'Unresolved strong symbol names ({len(unresolved)}): {unresolved[:12]}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ('dump', 'host', 'sources', 'vndk', 'policy', 'extracted', 'shim', 'images', 'matrices'):
        parser.add_argument('--' + arg, type=lambda p: Path(p).resolve())
    opts = parser.parse_args()
    os.chdir(ROOT)
    files = inventory(opts.dump)
    print(f'{len(files)} inventory entries')
    if opts.images:
        check(opts.host, '--images needs --host')
        check_boot(opts.images, opts.host)
    check_init(files, opts.host)
    check_xml(opts.host, opts.sources)
    if opts.matrices:
        check(opts.host and opts.dump, '--matrices needs --host and --dump')
        check_matrices(opts.host, opts.dump, opts.matrices)
    if opts.policy:
        check(opts.host, '--policy needs --host')
        for name, flags in [('file', []), ('service', ['-s']), ('hwservice', ['-l']), ('property', ['-p'])]:
            subprocess.run([opts.host / 'checkfc', *flags, opts.policy, f'sepolicy/vendor/{name}_contexts'], check=True)
    if opts.vndk:
        check(opts.extracted, '--vndk needs --extracted (post-fixup proprietary directory)')
        check_elf(files, opts.extracted, opts.vndk, opts.shim)


if __name__ == '__main__':
    main()
