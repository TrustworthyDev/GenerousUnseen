# -*- mode: python ; coding: utf-8 -*-
#
# Paths are resolved relative to THIS spec file so the build works from wherever
# the repository is checked out (it used to hardcode e:\Test\Testing, which broke
# the build on any other machine / folder). SPECPATH is provided by PyInstaller;
# fall back to the current working directory if it isn't defined.
import os

try:
    HERE = os.path.abspath(SPECPATH)
except NameError:
    HERE = os.path.abspath(os.getcwd())

SCRIPT = os.path.join(HERE, 'capture_gui.py')
ICON = os.path.join(HERE, 'icon.ico')


a = Analysis(
    [SCRIPT],
    pathex=[HERE],
    binaries=[],
    datas=[(ICON, '.')],
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.datas,
    [],
    name='GenerousMonitor',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    upx_exclude=[],
    runtime_tmpdir=None,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    uac_admin=True,
    icon=[ICON],
)
