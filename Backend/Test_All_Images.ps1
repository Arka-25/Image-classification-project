# Test_All_Images.ps1
# Make sure your FastAPI server is running before executing this script

$baseUrl = "http://127.0.0.1:8000/predict"
$dataPath = "D:\Arka AI Project\Data"

# Loop through class folders
Get-ChildItem -Path $dataPath -Directory | ForEach-Object {
    $className = $_.Name
    Write-Host "---------------------------"
    Write-Host "Testing images in class: $className"
    Write-Host "---------------------------"

    # Loop through images in the folder
    Get-ChildItem -Path $_.FullName -File | ForEach-Object {
        $imgPath = $_.FullName
        Write-Host "Sending image: $imgPath"

        try {
            # Send POST request with binary file
            $response = Invoke-RestMethod -Uri $baseUrl -Method Post -InFile $imgPath -ContentType "multipart/form-data"
            Write-Host "Response: $($response | ConvertTo-Json -Compress)"
        }
        catch {
            Write-Host "Error sending image: $_"
        }
        Write-Host "---------------------------"
    }
}
