# 测试QR码API
Write-Host "=== 测试登录 ==="
$loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
$loginData = $loginResponse.Content | ConvertFrom-Json
Write-Host "登录状态: $($loginData.success)"
Write-Host "用户: $($loginData.data.realName)"

$token = $loginData.data.token
$headers = @{
    "Authorization" = "Bearer $token"
}

Write-Host "`n=== 测试获取QR码Token ==="
try {
    $qrResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/7/qr-token" -Method GET -Headers $headers
    Write-Host "QR码Token API状态: $($qrResponse.StatusCode)"
    
    $qrData = $qrResponse.Content | ConvertFrom-Json
    Write-Host "获取成功: $($qrData.success)"
    Write-Host "Token: $($qrData.data.token)"
    Write-Host "过期时间: $($qrData.data.expiresAt)"
    Write-Host "空间名称: $($qrData.data.spaceName)"
    
    Write-Host "`n=== 测试QR码签到 ==="
    $checkinResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/checkin" -Method POST -ContentType "application/json" -Headers $headers -Body "{`"reservationId`":7,`"token`":`"$($qrData.data.token)`"}"
    Write-Host "签到API状态: $($checkinResponse.StatusCode)"
    
    $checkinData = $checkinResponse.Content | ConvertFrom-Json
    Write-Host "签到成功: $($checkinData.success)"
    Write-Host "消息: $($checkinData.message)"
    if ($checkinData.success) {
        Write-Host "空间: $($checkinData.data.spaceName)"
        Write-Host "签到时间: $($checkinData.data.checkInTime)"
        Write-Host "信誉分奖励: $($checkinData.data.rewardPoints)"
    }
} catch {
    Write-Host "错误: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $errorResponse = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($errorResponse)
        $errorBody = $reader.ReadToEnd()
        Write-Host "错误详情: $errorBody"
    }
}
