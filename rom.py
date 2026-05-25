import importlib.util
import pathlib


def import_from_path(module_name, filepath):
    spec = importlib.util.spec_from_file_location(module_name, filepath)
    if spec is None or spec.loader is None:
        raise ImportError(f"Could not import '{module_name}' from '{str(filepath)!r}'")
    module = importlib.util.module_from_spec(spec)
    if module is None:
        raise ImportError(f"Could not import '{module_name}' from '{str(filepath)!r}'")
    spec.loader.exec_module(module)
    return module

def process_python_rom_template(_: bytes, filepath: pathlib.Path) -> bytes:
    module = import_from_path("_rom", filepath)
    if not hasattr(module, "rom") or not callable(module.rom):
        raise RuntimeError(f"file {str(filepath)!r} must define a rom() function")
    rom_contents = module.rom()
    if not isinstance(rom_contents, bytes):
        raise TypeError(f"rom() returned {type(rom_contents)} instead of bytes (file {str(filepath)!r})")
    return rom_contents
