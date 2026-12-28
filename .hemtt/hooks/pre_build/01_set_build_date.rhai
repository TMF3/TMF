// Sets BUILD to the build date, only in the built files
let file = HEMTT_VFS.join("addons").join("main").join("script_mod.hpp");
let script_mod = file.open_file().read();
let build_date = date("[year repr:last_two][month][day]");
script_mod.replace("BUILD 000000", "BUILD " + build_date);
file.create_file().write(script_mod);
print("Build date set to " + build_date);
