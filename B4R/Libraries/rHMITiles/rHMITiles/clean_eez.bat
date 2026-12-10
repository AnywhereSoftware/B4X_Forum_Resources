@echo off
cd /d "%~dp0"
echo Cleaning EEZ Studio generated files in %CD%...

for %%F in (
    .eez-project-build
    actions.c
    actions.h
    fonts.c
    fonts.h
    images.c
    images.h
    screens.c
    screens.h
    structs.h
    styles.c
    styles.h
    ui.c
    ui.h
    vars.c
    vars.h
) do (
    if exist "%%F" (
        del /f /q "%%F"
        echo Deleted %%F
    )
)

for %%F in (ui_font_*.c ui_font_*.h ui_img_*.c ui_img_*.h) do (
    if exist "%%F" (
        del /f /q "%%F"
        echo Deleted %%F
    )
)

for %%F in (*.eez-project *.eez-project-ui-state) do (
    if exist "%%F" (
        del /f /q "%%F"
        echo Deleted %%F
    )
)

echo Done. rEEZStudio.h, rEEZStudio.cpp, and c.bat kept intact.
REM pause
