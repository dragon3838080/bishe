# 完整的签到流程测试
Write-Host "=== 完整签到流程测试 ===" -ForegroundColor Green

# 1. 注册用户
Write-Host "`n1. 注册测试用户..." -ForegroundColor Yellow
try {
    $registerBody = @{
        username = "testuser001"
        password = "123456"
        realName = "测试用户"
        email = "test@example.com"
        phone = "13800138000"
        studentId = "2024001"
    } | ConvertTo-Json

    $registerResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/user/register" -Method POST -ContentType "application/json" -Body $registerBody
    $registerData = $registerResponse.Content | ConvertFrom-Json
    
    if ($registerData.success) {
        Write-Host "✅ 用户注册成功" -ForegroundColor Green
    } else {
        Write-Host "⚠️ 用户可能已存在: $($registerData.message)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠️ 注册请求异常，可能用户已存在" -ForegroundColor Yellow
}

# 2. 登录获取token
Write-Host "`n2. 用户登录..." -ForegroundColor Yellow
try {
    $loginBody = @{
        username = "testuser001"
        password = "123456"
    } | ConvertTo-Json

    $loginResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/user/login" -Method POST -ContentType "application/json" -Body $loginBody
    $loginData = $loginResponse.Content | ConvertFrom-Json
    
    if ($loginData.success) {
        $token = $loginData.data.token
        $userId = $loginData.data.user.id
        Write-Host "✅ 登录成功，用户ID: $userId" -ForegroundColor Green
        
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

# 3. 创建预约
Write-Host "`n3. 创建测试预约..." -ForegroundColor Yellow
try {
    $startTime = (Get-Date).AddMinutes(5).ToString("yyyy-MM-ddTHH:mm:ss")
    $endTime = (Get-Date).AddHours(2).ToString("yyyy-MM-ddTHH:mm:ss")
    
    $reservationBody = @{
        spaceId = 1
        startTime = $startTime
        endTime = $endTime
        purpose = "测试签到功能"
        participantsCount = 1
        remark = "自动化测试"
    } | ConvertTo-Json

    $reservationResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations" -Method POST -ContentType "application/json" -Headers $headers -Body $reservationBody
    $reservationData = $reservationResponse.Content | ConvertFrom-Json
    
    if ($reservationData.success) {
        $reservationId = $reservationData.data.id
        Write-Host "✅ 预约创建成功，预约ID: $reservationId" -ForegroundColor Green
    } else {
        Write-Host "❌ 预约创建失败: $($reservationData.message)" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ 预约创建请求失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 4. 获取QR码Token
Write-Host "`n4. 获取QR码Token..." -ForegroundColor Yellow
try {
    $qrResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/$reservationId/qr-token" -Method GET -Headers $headers
    $qrData = $qrResponse.Content | ConvertFrom-Json
    
    if ($qrData.success) {
        $qrToken = $qrData.data.token
        Write-Host "✅ QR码Token获取成功" -ForegroundColor Green
    } else {
        Write-Host "❌ QR码Token获取失败: $($qrData.message)" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ QR码Token请求失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 5. 执行签到
Write-Host "`n5. 执行QR码签到..." -ForegroundColor Yellow
try {
    $checkinBody = @{
        reservationId = $reservationId
        token = $qrToken
    } | ConvertTo-Json

    $checkinResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/checkin" -Method POST -ContentType "application/json" -Headers $headers -Body $checkinBody
    $checkinData = $checkinResponse.Content | ConvertFrom-Json
    
    if ($checkinData.success) {
        Write-Host "✅ 签到成功！" -ForegroundColor Green
        Write-Host "   空间: $($checkinData.data.spaceName)" -ForegroundColor Cyan
        Write-Host "   签到时间: $($checkinData.data.checkInTime)" -ForegroundColor Cyan
        Write-Host "   信誉分: $($checkinData.data.creditScore)" -ForegroundColor Cyan
        Write-Host "   奖励分数: +$($checkinData.data.rewardPoints)" -ForegroundColor Cyan
    } else {
        Write-Host "❌ 签到失败: $($checkinData.message)" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ 签到请求失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 6. 测试签到历史API
Write-Host "`n6. 测试签到历史API..." -ForegroundColor Yellow
try {
    $historyResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/sign-in/history?page=0&size=10" -Method GET -Headers $headers
    $historyData = $historyResponse.Content | ConvertFrom-Json
    
    if ($historyData.success) {
        Write-Host "✅ 签到历史API调用成功！" -ForegroundColor Green
        Write-Host "   总记录数: $($historyData.data.totalElements)" -ForegroundColor Cyan
        Write-Host "   当前页记录数: $($historyData.data.content.Count)" -ForegroundColor Cyan
        
        if ($historyData.data.content.Count -gt 0) {
            $latestRecord = $historyData.data.content[0]
            Write-Host "`n📋 最新签到记录:" -ForegroundColor Magenta
            Write-Host "   记录ID: $($latestRecord.id)" -ForegroundColor White
            Write-Host "   空间名称: $($latestRecord.spaceName)" -ForegroundColor White
            Write-Host "   空间位置: $($latestRecord.spaceLocation)" -ForegroundColor White
            Write-Host "   签到时间: $($latestRecord.signInTime)" -ForegroundColor White
            Write-Host "   是否准时: $($latestRecord.onTime)" -ForegroundColor White
            Write-Host "   信誉分变化: +$($latestRecord.creditChange)" -ForegroundColor White
        }
    } else {
        Write-Host "❌ 签到历史API失败: $($historyData.message)" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ 签到历史API请求失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== 测试完成 ===" -ForegroundColor Green
Write-Host "🎉 签到记录存储功能修复验证完成！" -ForegroundColor Magenta
