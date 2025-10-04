# 最终测试QR码功能
$loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
$loginData = $loginResponse.Content | ConvertFrom-Json
$token = $loginData.data.token

$headers = @{
    "Authorization" = "Bearer $token"
}

Write-Host "=== 测试获取QR码Token (预约ID: 7) ==="
try {
    $qrResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/7/qr-token" -Method GET -Headers $headers
    Write-Host "QR码Token API状态: $($qrResponse.StatusCode)"
    
    $qrData = $qrResponse.Content | ConvertFrom-Json
    Write-Host "获取成功: $($qrData.success)"
    Write-Host "Token: $($qrData.data.token)"
    Write-Host "过期时间: $($qrData.data.expiresAt)"
    
    # 生成微信扫码URL
    $wechatUrl = "http://localhost:5173/wechat-checkin?reservationId=7&token=$($qrData.data.token)"
    Write-Host ""
    Write-Host "=== 微信扫码签到URL ==="
    Write-Host $wechatUrl
    Write-Host ""
    Write-Host "请用微信扫描包含此URL的QR码进行签到测试"
    
} catch {
    Write-Host "错误: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $errorStream = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($errorStream)
        $errorBody = $reader.ReadToEnd()
        Write-Host "错误详情: $errorBody"
    }
}
