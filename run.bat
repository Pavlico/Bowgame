@echo off
echo "Opening simulator..."

:: Ścieżki
set compilerPath=C:\Users\Paulincia\Documents\Pawcio\PlaydateSDK\bin\pdc
set simulatorPath=C:\Users\Paulincia\Documents\Pawcio\PlaydateSDK\bin\PlaydateSimulator
set sourcePath=.\Source
set outputPath=.\Output.pdx

:: Wyświetlanie ścieżek
echo Compiler path:  %compilerPath%
echo Simulator path: %simulatorPath%
echo Source path:    %sourcePath%
echo Output path:    %outputPath%

echo.
echo "Compiling source..."
"%compilerPath%" "%sourcePath%" "%outputPath%"

echo.
echo "Opening simulator..."
"%simulatorPath%" "%outputPath%"