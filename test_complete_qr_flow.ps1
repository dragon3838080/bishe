# 完整的QR码签到流程测试脚本

Write-Host "🎯 开始完整的QR码签到流程测试" -ForegroundColor Green
Write-Host "=" * 50

# 1. 管理员登录
Write-Host "`n📋 步骤1: 管理员登录" -ForegroundColor Yellow
try {
    $adminResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"admin","password":"123456"}'
    $adminJson = $adminResponse.Content | ConvertFrom-Json
    $adminToken = $adminJson.data.token
    $adminHeaders = @{ "Authorization" = "Bearer $adminToken" }
    Write-Host "✅ 管理员登录成功" -ForegroundColor Green
    Write-Host "   Token: $($adminToken.Substring(0, 20))..."
} catch {
    Write-Host "❌ 管理员登录失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 2. 学生登录
Write-Host "`n📋 步骤2: 学生登录" -ForegroundColor Yellow
try {
    $studentResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
    $studentJson = $studentResponse.Content | ConvertFrom-Json
    $studentToken = $studentJson.data.token
    $studentHeaders = @{ "Authorization" = "Bearer $studentToken" }
    Write-Host "✅ 学生登录成功" -ForegroundColor Green
    Write-Host "   Token: $($studentToken.Substring(0, 20))..."
} catch {
    Write-Host "❌ 学生登录失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 3. 创建测试预约
Write-Host "`n📋 步骤3: 创建测试预约" -ForegroundColor Yellow
try {
    $createResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/test/create-current-reservation" -Method POST
    $createJson = $createResponse.Content | ConvertFrom-Json
    $reservationId = $createJson.data.id
    Write-Host "✅ 创建预约成功" -ForegroundColor Green
    Write-Host "   预约ID: $reservationId"
    Write-Host "   空间: $($createJson.data.space.name)"
    Write-Host "   开始时间: $($createJson.data.startTime)"
} catch {
    Write-Host "❌ 创建预约失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 4. 管理员生成签到码
Write-Host "`n📋 步骤4: 管理员生成签到码" -ForegroundColor Yellow
try {
    $qrResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/$reservationId/qr-token" -Method GET -Headers $adminHeaders
    $qrJson = $qrResponse.Content | ConvertFrom-Json
    $qrToken = $qrJson.data.token
    Write-Host "✅ 生成签到码成功" -ForegroundColor Green
    Write-Host "   QR Token: $($qrToken.Substring(0, 20))..."
    Write-Host "   过期时间: $($qrJson.data.expiresAt)"
} catch {
    Write-Host "❌ 生成签到码失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 5. 生成静态QR码内容（用于扫码测试）
Write-Host "`n📋 步骤5: 生成静态QR码内容" -ForegroundColor Yellow
$staticQRContent = "CAMPUS_SPACE_QR|spaceId=A102|spaceName=A102教室|location=图书馆4楼"
Write-Host "✅ 静态QR码内容: $staticQRContent" -ForegroundColor Green

# 6. 学生扫码签到（模拟静态QR码扫描）
Write-Host "`n📋 步骤6: 学生扫码签到" -ForegroundColor Yellow
try {
    $checkinBody = @{
        spaceId = "A102"
        spaceName = "A102教室"
        location = "图书馆4楼"
    } | ConvertTo-Json
    
    $checkinResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/static-checkin" -Method POST -ContentType "application/json" -Body $checkinBody -Headers $studentHeaders
    $checkinJson = $checkinResponse.Content | ConvertFrom-Json
    Write-Host "✅ 扫码签到成功!" -ForegroundColor Green
    Write-Host "   签到时间: $($checkinJson.data.checkInTime)"
    Write-Host "   状态: $($checkinJson.data.status)"
    Write-Host "   奖励积分: +5" -ForegroundColor Cyan
} catch {
    $errorContent = ""
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $errorContent = $reader.ReadToEnd()
        $reader.Close()
    }
    Write-Host "❌ 扫码签到失败: $errorContent" -ForegroundColor Red
}

# 7. 验证签到结果
Write-Host "`n📋 步骤7: 验证签到结果" -ForegroundColor Yellow
try {
    $verifyResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/my" -Method GET -Headers $studentHeaders
    $verifyJson = $verifyResponse.Content | ConvertFrom-Json
    $updatedReservation = $verifyJson.data.content | Where-Object { $_.id -eq $reservationId }
    
    if ($updatedReservation -and $updatedReservation.status -eq "CHECKED_IN") {
        Write-Host "✅ 签到状态验证成功!" -ForegroundColor Green
        Write-Host "   预约状态: $($updatedReservation.status)"
        Write-Host "   签到时间: $($updatedReservation.checkInTime)"
    } else {
        Write-Host "❌ 签到状态验证失败" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ 验证签到结果失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n🎉 完整流程测试完成!" -ForegroundColor Green
Write-Host "=" * 50

# 8. 提供前端测试指南
Write-Host "`n📱 前端测试指南:" -ForegroundColor Cyan
Write-Host "1. 管理员登录: http://localhost:5173/login (admin/123456)"
Write-Host "2. 访问签到码管理: 点击用户头像 -> 签到码管理"
Write-Host "3. 为预约ID $reservationId 生成签到码"
Write-Host ""
Write-Host "4. 学生登录: http://localhost:5173/login (student001/123456)"
Write-Host "5. 访问我的预约: http://localhost:5173/reservations"
Write-Host "6. 点击预约ID $reservationId 的'扫码签到'按钮"
Write-Host "7. 允许摄像头权限，扫描静态QR码"
Write-Host ""
Write-Host "静态QR码内容: $staticQRContent"
Write-Host "可以用任何QR码生成器生成此内容进行测试"
