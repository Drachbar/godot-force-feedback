#!/usr/bin/env python
import os
import subprocess

env = SConscript("godot-cpp/SConstruct")

env.Append(CPPPATH=["src/", "thirdparty/SDL3/include"])

sources = Glob("src/*.cpp")
bin_dir = "addons/force_feedback/bin"

if env["platform"] == "windows":
    env.Append(LIBPATH=["thirdparty/SDL3/lib/x64"])
    env.Append(LIBS=["SDL3"])
else:
    # Linux/macOS: link against SDL3 found via pkg-config (point
    # PKG_CONFIG_PATH at a custom SDL3 install to use that instead).
    if "PKG_CONFIG_PATH" in os.environ:
        env["ENV"]["PKG_CONFIG_PATH"] = os.environ["PKG_CONFIG_PATH"]
    env.ParseConfig("pkg-config sdl3 --cflags --libs")

if env["platform"] == "linux":
    # Find the bundled libSDL3.so.0 next to our library, and drop the
    # build-machine rpath that SDL3's pkg-config file adds.
    env["LINKFLAGS"] = [f for f in env["LINKFLAGS"] if "-rpath" not in str(f)]
    env.Append(RPATH=[env.Literal("\\$$ORIGIN")])

lib = env.SharedLibrary(
    "{}/ffb{}{}".format(bin_dir, env["suffix"], env["SHLIBSUFFIX"]),
    source=sources,
)

if env["platform"] == "windows":
    sdl_dll = env.Command(
        bin_dir + "/SDL3.dll",
        "thirdparty/SDL3/lib/x64/SDL3.dll",
        Copy("$TARGET", "$SOURCE"),
    )
    env.Depends(lib, sdl_dll)

if env["platform"] == "linux":
    # Bundle the SDL3 we linked against, under its soname.
    sdl_libdir = subprocess.check_output(
        ["pkg-config", "--variable=libdir", "sdl3"], text=True, env=env["ENV"]
    ).strip()
    sdl_so = env.Command(
        bin_dir + "/libSDL3.so.0",
        os.path.realpath(os.path.join(sdl_libdir, "libSDL3.so.0")),
        Copy("$TARGET", "$SOURCE"),
    )
    env.Depends(lib, sdl_so)

Default(lib)
