# 测试API脚本
Write-Host "=== 测试登录API ==="
$loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
$loginData = $loginResponse.Content | ConvertFrom-Json
$token = $loginData.data.token
Write-Host "登录成功，Token: $($token.Substring(0,20))..."

Write-Host "`n=== 测试获取我的预约API ==="
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
}

$reservationResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/my?page=0&size=10" -Method GET -Headers $headers
Write-Host "预约API响应状态: $($reservationResponse.StatusCode)"
Write-Host "预约API响应内容:"
$reservationResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10
