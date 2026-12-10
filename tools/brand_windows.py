"""Create an ICO from the native SVG render and brand a clean export template."""
from pathlib import Path
import ctypes
from ctypes import wintypes
import shutil
import struct
import subprocess
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]

def version_block(key, value=b'', children=(), kind=1, value_length=None):
    data = bytearray(b'\0'*6 + (key+'\0').encode('utf-16le'))
    data.extend(b'\0'*(-len(data)%4))
    data.extend(value)
    for child in children:
        data.extend(b'\0'*(-len(data)%4))
        data.extend(child)
    length = (len(value)//2 if kind == 1 else len(value)) if value_length is None else value_length
    struct.pack_into('<HHH',data,0,len(data),length,kind)
    return bytes(data)

def version_resource():
    values = {'CompanyName':'Lightko','FileDescription':'OroCranium — Head & Neck Atlas',
              'ProductName':'OroCranium','FileVersion':'0.3.0','ProductVersion':'0.3.0',
              'OriginalFilename':'OroCranium.exe','LegalCopyright':'Application code and interface: Lightko'}
    strings = [version_block(k,(v+'\0').encode('utf-16le')) for k,v in values.items()]
    info = version_block('StringFileInfo',children=[version_block('040904B0',children=strings)])
    translation = version_block('VarFileInfo',children=[version_block('Translation',struct.pack('<HH',0x0409,1200),kind=0)])
    fixed = struct.pack('<13I',0xFEEF04BD,0x10000,3,0,3,0,0x3F,0,0x40004,1,0,0,0)
    return version_block('VS_VERSION_INFO',fixed,[info,translation],kind=0)

def brand_template():
    godot = ROOT / '.tools/godot/Godot_v3.6.1-stable_win64.exe'
    result = subprocess.run([str(godot),'--path',str(ROOT/'app'),'--no-window','-s',str(ROOT/'tools/render_icon.gd')],
                            capture_output=True,timeout=30,creationflags=subprocess.CREATE_NO_WINDOW)
    if result.returncode:
        raise RuntimeError('Icon render failed: '+result.stdout.decode(errors='replace'))
    icon_path = ROOT / 'app/brand/OroCranium.ico'
    with Image.open(ROOT/'app/brand/icon.png') as image:
        image.save(icon_path,format='ICO',sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
    target = ROOT / 'build/OroCranium-export-template.exe'
    shutil.copy2(ROOT/'.tools/godot/windows_64_release.exe',target)
    data = icon_path.read_bytes()
    _,_,count = struct.unpack_from('<HHH',data)
    group = bytearray(struct.pack('<HHH',0,1,count))
    kernel = ctypes.WinDLL('kernel32',use_last_error=True)
    kernel.BeginUpdateResourceW.argtypes = [wintypes.LPCWSTR,wintypes.BOOL]
    kernel.BeginUpdateResourceW.restype = wintypes.HANDLE
    kernel.UpdateResourceW.argtypes = [wintypes.HANDLE,ctypes.c_void_p,ctypes.c_void_p,wintypes.WORD,ctypes.c_void_p,wintypes.DWORD]
    kernel.UpdateResourceW.restype = wintypes.BOOL
    kernel.EndUpdateResourceW.argtypes = [wintypes.HANDLE,wintypes.BOOL]
    kernel.EndUpdateResourceW.restype = wintypes.BOOL
    handle = kernel.BeginUpdateResourceW(str(target),False)
    if not handle: raise ctypes.WinError(ctypes.get_last_error())
    success = False
    try:
        for index in range(count):
            w,h,colors,reserved,planes,bpp,length,offset = struct.unpack_from('<BBBBHHII',data,6+index*16)
            payload = ctypes.create_string_buffer(data[offset:offset+length])
            if not kernel.UpdateResourceW(handle,3,index+1,1033,payload,length):
                raise ctypes.WinError(ctypes.get_last_error())
            group.extend(struct.pack('<BBBBHHIH',w,h,colors,reserved,planes,bpp,length,index+1))
        payload = ctypes.create_string_buffer(bytes(group))
        if not kernel.UpdateResourceW(handle,14,1,1033,payload,len(group)):
            raise ctypes.WinError(ctypes.get_last_error())
        group_name = ctypes.c_wchar_p('GODOT_ICON')
        if not kernel.UpdateResourceW(handle,14,ctypes.cast(group_name,ctypes.c_void_p),1033,payload,len(group)):
            raise ctypes.WinError(ctypes.get_last_error())
        version = version_resource()
        payload = ctypes.create_string_buffer(version)
        if not kernel.UpdateResourceW(handle,16,1,1033,payload,len(version)):
            raise ctypes.WinError(ctypes.get_last_error())
        success = True
    finally:
        if not kernel.EndUpdateResourceW(handle,not success): raise ctypes.WinError(ctypes.get_last_error())
    return target

if __name__ == '__main__':
    print(brand_template())
