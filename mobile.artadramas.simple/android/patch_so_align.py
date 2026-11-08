"""Lower ELF LOAD alignment so Android 12 package installer accepts the APK.

Flutter's engine ships .so files aligned to 64 KiB. Galaxy A04 reports
"Не удалось обработать пакет" for that alignment. 4 KiB is valid because
every 64 KiB-aligned segment is also 4 KiB-aligned.
"""
import struct
import sys
import zipfile
from pathlib import Path


def patch_elf(blob: bytes) -> bytes:
    if blob[:4] != b"\x7fELF":
        return blob
    data = bytearray(blob)
    elf_class = data[4]
    if elf_class == 1:
        phoff = struct.unpack_from("<I", data, 28)[0]
        phentsize = struct.unpack_from("<H", data, 42)[0]
        phnum = struct.unpack_from("<H", data, 44)[0]
        align_at = 28
        align_fmt = "<I"
    elif elf_class == 2:
        phoff = struct.unpack_from("<Q", data, 32)[0]
        phentsize = struct.unpack_from("<H", data, 54)[0]
        phnum = struct.unpack_from("<H", data, 56)[0]
        align_at = 48
        align_fmt = "<Q"
    else:
        return blob
    for index in range(phnum):
        off = phoff + index * phentsize
        p_type = struct.unpack_from("<I", data, off)[0]
        if p_type == 1:
            struct.pack_into(align_fmt, data, off + align_at, 4096)
    return bytes(data)


def main() -> None:
    apk = Path(sys.argv[1])
    tmp = apk.with_suffix(".tmp")
    with zipfile.ZipFile(apk, "r") as source, zipfile.ZipFile(tmp, "w") as out:
        for info in source.infolist():
            body = source.read(info.filename)
            if info.filename.startswith("lib/") and info.filename.endswith(".so"):
                body = patch_elf(body)
            out.writestr(info, body)
    tmp.replace(apk)


if __name__ == "__main__":
    main()
