# 完整测试QR码功能
Write-Host "=== 测试登录 ==="
$loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
$loginData = $loginResponse.Content | ConvertFrom-Json
Write-Host "登录状态: $($loginData.success)"
Write-Host "用户: $($loginData.data.realName)"

$token = $loginData.data.token
$headers = @{
    "Authorization" = "Bearer $token"
}

Write-Host "`n=== 获取我的预约列表 ==="
try {
    $reservationResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/my?page=0&size=10" -Method GET -Headers $headers
    $reservationData = $reservationResponse.Content | ConvertFrom-Json
    
    if ($reservationData.data.content.Count -gt 0) {
        $testReservation = $reservationData.data.content[0]
        Write-Host "使用预约ID: $($testReservation.id)"
        Write-Host "空间: $($testReservation.spaceName)"
        Write-Host "时间: $($testReservation.startTime) - $($testReservation.endTime)"
        
        Write-Host "`n=== 测试获取QR码Token ==="
        try {
            $qrResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/$($testReservation.id)/qr-token" -Method GET -Headers $headers
            Write-Host "QR码Token API状态: $($qrResponse.StatusCode)"
            
            $qrData = $qrResponse.Content | ConvertFrom-Json
            Write-Host "获取成功: $($qrData.success)"
            Write-Host "Token: $($qrData.data.token)"
            Write-Host "过期时间: $($qrData.data.expiresAt)"
            Write-Host "空间名称: $($qrData.data.spaceName)"
            
            # 生成微信扫码URL
            $wechatUrl = "http://localhost:5173/wechat-checkin?reservationId=$($testReservation.id)&token=$($qrData.data.token)"
            Write-Host "`n=== 微信扫码签到URL ==="
            Write-Host "URL: $wechatUrl"
            Write-Host "请用微信扫描包含此URL的QR码进行签到测试"
            
            Write-Host "`n=== 测试QR码签到API ==="
            try {
                $requestBody = @{
                    reservationId = $testReservation.id
                    token = $qrData.data.token
                } | ConvertTo-Json
                $checkinResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/checkin" -Method POST -ContentType "application/json" -Headers $headers -Body $requestBody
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
                Write-Host "签到失败: $($_.Exception.Message)"
                if ($_.Exception.Response) {
                    $errorStream = $_.Exception.Response.GetResponseStream()
                    $reader = New-Object System.IO.StreamReader($errorStream)
                    $errorBody = $reader.ReadToEnd()
                    Write-Host "错误详情: $errorBody"
                }
            }
        } catch {
            Write-Host "获取QR码Token失败: $($_.Exception.Message)"
        }
    } else {
        Write-Host "没有找到预约记录"
    }
} catch {
    Write-Host "获取预约列表失败: $($_.Exception.Message)"
}
