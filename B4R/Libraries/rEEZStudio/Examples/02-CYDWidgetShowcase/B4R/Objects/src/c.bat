@echo off
set lib=rLovyanGFXEx
echo Creating %lib%.xml
echo =====================
@echo on
c:\Prog\jdk11\bin\java -jar c:\Daten\b4\b4r\tools\B4Rh2xml\B4Rh2xml.jar %lib%.h ../%lib%.xml
@echo off
echo =====================
pause
