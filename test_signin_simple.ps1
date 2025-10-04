# 简化的签到测试
Write-Host "=== 签到历史API测试 ===" -ForegroundColor Green

# 使用已有的测试用户登录
Write-Host "1. 登录测试用户..." -ForegroundColor Yellow

$loginBody = '{"username":"admin","password":"123456"}'

try {
    $loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/user/login" -Method POST -ContentType "application/json" -Body $loginBody
    $loginData = $loginResponse.Content | ConvertFrom-Json
    
    if ($loginData.success) {
        $token = $loginData.data.token
        Write-Host "登录成功" -ForegroundColor Green
        
        $headers = @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        }
        
        # 测试签到历史API
        Write-Host "2. 测试签到历史API..." -ForegroundColor Yellow
        
        $historyResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/sign-in/history?page=0&size=10" -Method GET -Headers $headers
        $historyData = $historyResponse.Content | ConvertFrom-Json
        
        Write-Host "API状态码: $($historyResponse.StatusCode)" -ForegroundColor Cyan
        Write-Host "API成功: $($historyData.success)" -ForegroundColor Cyan
        Write-Host "消息: $($historyData.message)" -ForegroundColor Cyan
        
        if ($historyData.success) {
            Write-Host "总记录数: $($historyData.data.totalElements)" -ForegroundColor Green
            Write-Host "当前页记录数: $($historyData.data.content.Count)" -ForegroundColor Green
            
            if ($historyData.data.content.Count -gt 0) {
                Write-Host "有签到记录存在！" -ForegroundColor Magenta
                $record = $historyData.data.content[0]
                Write-Host "最新记录ID: $($record.id)" -ForegroundColor White
                Write-Host "空间名称: $($record.spaceName)" -ForegroundColor White
            } else {
                Write-Host "暂无签到记录" -ForegroundColor Yellow
            }
        }
        
    } else {
        Write-Host "登录失败: $($loginData.message)" -ForegroundColor Red
    }
} catch {
    Write-Host "请求失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "测试完成" -ForegroundColor Green
