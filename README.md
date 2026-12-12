# MuJoCo Odin Bindings
[MuJoCo](https://mujoco.org/) is fantastic! Here is a set of Odin bindings for MuJoCo 4.1.0.

# Note to Self: Updating Bindings
1. Setup folder structure
```
mujoco/
  |---/mujoco-4.1.0 (downloaded release folder)
  |---/odin-bindings (this repo)
```

2. Update `bindgen.sjson` fields `inputs` and `clang_include_paths` to point to the MuJoCo release folder
 - Note: in `4.1.0` there is a case typo in the comments for `mjtSameFrame` that prevents my hacky post-processing from running correctly unless the correct case is used.

3. From `mujoco/` call [odin-c-bindgen](https://github.com/karl-zylinski/odin-c-bindgen/tree/main) with the `bindgen.sjson`
`/media/data/Programs/odin-c-bindgen/bindgen.bin ./bindgen.sjson`

4. `cd odin-bindings` and run the post processor `./_cleanup_scripts/_cleanup_scripts`.
- Converts array pointers to multi-pointers.
- Replaces integers with their enum types.
- Runs [odinfmt](https://github.com/DanielGavin/ols) with the `odinfmt.json` from this repository.
- Adds the `foreign import` statement to link to the `dll`. Note that this has hardcoded versions and needs manual fixing.


YOU ARE HERE




5. Delete otherwise-empty files.

6. Change functions taking integers to `enum` types.


# Building on Mac

1. Download MuJoCo
2. Copy the dylib into the project: `cp /Volumes/MuJoCo/mujoco.framework/Versions/A/libmujoco.3.8.0.dylib ~/GitHub/sotibot/mujoco/`
2. Fix the tool name by running this for your directory: `install_name_tool -change @rpath/mujoco.framework/Versions/A/libmujoco.3.8.0.dylib @executable_path/libmujoco.3.8.0.dylib ~/GitHub/sotibot/mujoco/tests/prog.bin`
