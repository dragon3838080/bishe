# 测试签到历史API
Write-Host "=== 测试签到历史记录API ===" -ForegroundColor Green

# 1. 先登录获取token
Write-Host "`n1. 用户登录..." -ForegroundColor Yellow
try {
    $loginBody = @{
        username = "student001"
        password = "123456"
    } | ConvertTo-Json

    $loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/user/login" -Method POST -ContentType "application/json" -Body $loginBody
    $loginData = $loginResponse.Content | ConvertFrom-Json
    
    if ($loginData.success) {
        $token = $loginData.data.token
        Write-Host "✅ 登录成功，Token: $($token.Substring(0, 20))..." -ForegroundColor Green
        
        $headers = @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        }
    } else {
        Write-Host "❌ 登录失败: $($loginData.message)" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ 登录请求失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 2. 测试签到历史API
Write-Host "`n2. 测试签到历史API..." -ForegroundColor Yellow
try {
    $historyResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/sign-in/history?page=0&size=10" -Method GET -Headers $headers
    Write-Host "✅ 签到历史API状态: $($historyResponse.StatusCode)" -ForegroundColor Green
    
    $historyData = $historyResponse.Content | ConvertFrom-Json
    Write-Host "API响应成功: $($historyData.success)" -ForegroundColor Cyan
    Write-Host "消息: $($historyData.message)" -ForegroundColor Cyan
    
    if ($historyData.success) {
        $content = $historyData.data.content
        Write-Host "签到记录总数: $($historyData.data.totalElements)" -ForegroundColor Cyan
        Write-Host "当前页记录数: $($content.Count)" -ForegroundColor Cyan
        
        if ($content.Count -gt 0) {
            Write-Host "`n📋 签到记录详情:" -ForegroundColor Magenta
            for ($i = 0; $i -lt [Math]::Min(3, $content.Count); $i++) {
                $record = $content[$i]
                Write-Host "  记录 $($i+1):" -ForegroundColor White
                Write-Host "    ID: $($record.id)" -ForegroundColor Gray
                Write-Host "    空间: $($record.spaceName)" -ForegroundColor Gray
                Write-Host "    位置: $($record.spaceLocation)" -ForegroundColor Gray
                Write-Host "    签到时间: $($record.signInTime)" -ForegroundColor Gray
                Write-Host "    是否准时: $($record.onTime)" -ForegroundColor Gray
                Write-Host "    信誉分变化: +$($record.creditChange)" -ForegroundColor Gray
                Write-Host ""
            }
        } else {
            Write-Host "📝 暂无签到记录" -ForegroundColor Yellow
        }
    } else {
        Write-Host "❌ API返回失败: $($historyData.message)" -ForegroundColor Red
    }
    
} catch {
    Write-Host "❌ 签到历史API请求失败: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Response) {
        $errorResponse = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($errorResponse)
        $errorContent = $reader.ReadToEnd()
        Write-Host "错误详情: $errorContent" -ForegroundColor Red
    }
}

# 3. 测试带日期过滤的API
Write-Host "`n3. 测试带日期过滤的签到历史..." -ForegroundColor Yellow
try {
    $today = Get-Date -Format "yyyy-MM-dd"
    $yesterday = (Get-Date).AddDays(-1).ToString("yyyy-MM-dd")
    
    $filteredUrl = "http://localhost:8888/campus/v1/api/reservations/sign-in/history?page=0&size=10&startDate=$yesterday&endDate=$today"
    $filteredResponse = Invoke-WebRequest -Uri $filteredUrl -Method GET -Headers $headers
    
    Write-Host "✅ 带日期过滤的API状态: $($filteredResponse.StatusCode)" -ForegroundColor Green
    
    $filteredData = $filteredResponse.Content | ConvertFrom-Json
    Write-Host "过滤结果成功: $($filteredData.success)" -ForegroundColor Cyan
    Write-Host "过滤记录数: $($filteredData.data.totalElements)" -ForegroundColor Cyan
    
} catch {
    Write-Host "❌ 带日期过滤的API请求失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== 测试完成 ===" -ForegroundColor Green
