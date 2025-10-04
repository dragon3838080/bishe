# 简单测试API
Write-Host "=== 测试登录 ==="
$loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
$loginData = $loginResponse.Content | ConvertFrom-Json
Write-Host "登录状态: $($loginData.success)"
Write-Host "用户ID: $($loginData.data.userId)"

$token = $loginData.data.token
Write-Host "`n=== 测试获取预约 ==="
$headers = @{
    "Authorization" = "Bearer $token"
}

try {
    $reservationResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/my?page=0&size=10" -Method GET -Headers $headers
    Write-Host "预约API状态: $($reservationResponse.StatusCode)"
    Write-Host "响应内容长度: $($reservationResponse.Content.Length)"
    Write-Host "前200个字符: $($reservationResponse.Content.Substring(0, [Math]::Min(200, $reservationResponse.Content.Length)))"
} catch {
    Write-Host "错误: $($_.Exception.Message)"
}
