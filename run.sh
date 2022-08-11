compilerPath='/home/deck/Documents/playdate/playdate-sdk/src/playdate-sdk-1.12.2/bin/pdc'
simulatorPath='/home/deck/Documents/playdate/playdate-sdk/src/playdate-sdk-1.12.2/bin/PlaydateSimulator'
sourcePath='./Source'
outputPath='./output.pdx'
# pdc [sourcepath] [outputpath]

echo "Compiler path:  $compilerPath"
echo "Simulator path: $simulatorPath"
echo "Source path:    $sourcePath"
echo "Output path:    $outputPath"
echo ""
echo "Compile source..."
$compilerPath $sourcePath $outputPath

echo "Opening simulator..."
$simulatorPath $outputPath