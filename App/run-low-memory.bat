@echo off
set "TEMP=D:\Temp"
set "TMP=D:\Temp"
set "DART_VM_OPTIONS=--old_gen_heap_size=768 --use_compactor=true --compactor_tasks=1"
echo Starting Green Africa Farm Flutter Web on Port 3000 (Optimized Memory Mode)...
flutter run -d web-server --web-port 3000 --web-hostname 0.0.0.0
pause

