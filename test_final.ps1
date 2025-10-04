# 最终测试API
Write-Host "=== 测试登录 ==="
$loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
$loginData = $loginResponse.Content | ConvertFrom-Json
Write-Host "登录状态: $($loginData.success)"
Write-Host "用户: $($loginData.data.realName) ($($loginData.data.username))"

$token = $loginData.data.token
Write-Host "`n=== 测试获取预约 ==="
$headers = @{
    "Authorization" = "Bearer $token"
}

try {
    $reservationResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/my?page=0&size=10" -Method GET -Headers $headers
    Write-Host "预约API状态: $($reservationResponse.StatusCode)"
    
    $reservationData = $reservationResponse.Content | ConvertFrom-Json
    Write-Host "查询成功: $($reservationData.success)"
    Write-Host "消息: $($reservationData.message)"
    Write-Host "预约数量: $($reservationData.data.content.Count)"
    
    if ($reservationData.data.content.Count -gt 0) {
        Write-Host "`n=== 预约详情 ==="
        foreach ($reservation in $reservationData.data.content) {
            Write-Host "预约ID: $($reservation.id)"
            Write-Host "空间: $($reservation.spaceName)"
            Write-Host "位置: $($reservation.spaceLocation)"
            Write-Host "时间: $($reservation.startTime) - $($reservation.endTime)"
            Write-Host "用途: $($reservation.purpose)"
            Write-Host "状态: $($reservation.status)"
            Write-Host "创建时间: $($reservation.createdTime)"
            Write-Host "---"
        }
    } else {
        Write-Host "暂无预约记录"
    }
} catch {
    Write-Host "错误: $($_.Exception.Message)"
}
