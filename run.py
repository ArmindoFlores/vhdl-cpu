import glob
import pathlib
import typing

from vunit import VUnit
from vunit.ui.library import Library
from vunit.test.bench import TestBench

from rom import process_python_rom_template


def filename_with_suffix(filepath: pathlib.Path, replacement: str) -> str:
    components = filepath.name.split(".")
    if len(components) >= 3 and components[-2] == "rom":
        return ".".join(components[:-2]) + replacement
    return ".".join(components[:-1]) + replacement


class CPULibrary(Library):
    def __init__(self, *args, **kwargs) -> None:
        self._parent: CPUVUnit
        super().__init__(*args, **kwargs)

    @staticmethod
    def _default_rom_processor(contents: bytes, _: pathlib.Path) -> bytes:
        return contents
    
    def add_rom_files(self, pattern: str, processor: typing.Callable[[bytes, pathlib.Path], bytes] | None = None) -> None:
        files = glob.glob(pattern, recursive=True)
        processor = self._default_rom_processor if processor is None else processor

        for file in files:
            filepath = pathlib.Path(file)
            new_location = pathlib.Path(self._parent._output_path) / "roms" / filename_with_suffix(filepath, ".bin")
            new_location.parent.mkdir(parents=True, exist_ok=True)
            new_location.write_bytes(
                processor(filepath.read_bytes(), filepath)
            )
            self._parent.add_rom(
                filename_with_suffix(filepath, ""),
                self.name,
                str(new_location)
            )


class CPUVUnit(VUnit):
    def __init__(self, *args, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self._rom_files: dict[str, tuple[str, str]] = {}

    def add_rom(self, name: str, library: str, location: str) -> None:
        if name in self._rom_files:
            raise KeyError(f"Duplicate ROM {name!r}")
        self._rom_files[name] = (library, location)

    def _process_rom_files(self) -> None:
        for rom_name, (lib, rom_path) in self._rom_files.items():
            for testbench in self._test_bench_list.get_test_benches_in_library(lib):
                for configs in testbench.get_configuration_dicts():
                    for config in configs.values():
                        for name in config.generic_names:
                            if name.lower() == f"{rom_name.lower()}_rom_path":
                                config.set_generic(name, rom_path)
    
    def main(self, post_run = None) -> typing.NoReturn:
        self._process_rom_files()
        super().main(post_run)

    def library(self, library_name: str) -> CPULibrary:
        """
        Get a library

        :param library_name: The name of the library
        :returns: A :class:`.Library` object
        """
        if not self._project.has_library(library_name):
            raise KeyError(library_name)
        return CPULibrary(library_name, self, self._project, self._test_bench_list)


vu = CPUVUnit.from_argv(compile_builtins=False)
vu.add_vhdl_builtins()

lib = typing.cast(CPULibrary, vu.add_library("lib"))
lib.add_rom_files("rom/*.bin")
lib.add_rom_files("rom/*.rom.py", process_python_rom_template)

lib.add_source_file("src/arithmetic_right_shifter.vhd")
lib.add_source_file("src/left_shifter.vhd")
lib.add_source_file("src/right_shifter.vhd")
lib.add_source_file("src/adder.vhd")
lib.add_source_file("src/alu.vhd")

lib.add_source_file("src/multiplexer.vhd")
lib.add_source_file("src/register_n.vhd")
lib.add_source_file("src/rom.vhd")

lib.add_source_files("tb/*.vhd")

vu.main()
