# QR Code Flow Test Script

Write-Host "Starting QR Code Flow Test" -ForegroundColor Green

# 1. Admin Login
Write-Host "Step 1: Admin Login" -ForegroundColor Yellow
try {
    $adminResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"admin","password":"123456"}'
    $adminJson = $adminResponse.Content | ConvertFrom-Json
    $adminToken = $adminJson.data.token
    $adminHeaders = @{ "Authorization" = "Bearer $adminToken" }
    Write-Host "Admin login successful" -ForegroundColor Green
} catch {
    Write-Host "Admin login failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 2. Student Login
Write-Host "Step 2: Student Login" -ForegroundColor Yellow
try {
    $studentResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/auth/login" -Method POST -ContentType "application/json" -Body '{"username":"student001","password":"123456"}'
    $studentJson = $studentResponse.Content | ConvertFrom-Json
    $studentToken = $studentJson.data.token
    $studentHeaders = @{ "Authorization" = "Bearer $studentToken" }
    Write-Host "Student login successful" -ForegroundColor Green
} catch {
    Write-Host "Student login failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 3. Create Test Reservation
Write-Host "Step 3: Create Test Reservation" -ForegroundColor Yellow
try {
    $createResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/test/create-current-reservation" -Method POST
    $createJson = $createResponse.Content | ConvertFrom-Json
    $reservationId = $createJson.data.id
    Write-Host "Reservation created successfully" -ForegroundColor Green
    Write-Host "Reservation ID: $reservationId"
    Write-Host "Space: $($createJson.data.space.name)"
} catch {
    Write-Host "Create reservation failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 4. Admin Generate QR Code
Write-Host "Step 4: Admin Generate QR Code" -ForegroundColor Yellow
try {
    $qrResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/$reservationId/qr-token" -Method GET -Headers $adminHeaders
    $qrJson = $qrResponse.Content | ConvertFrom-Json
    $qrToken = $qrJson.data.token
    Write-Host "QR Code generated successfully" -ForegroundColor Green
    Write-Host "QR Token: $($qrToken.Substring(0, 20))..."
} catch {
    Write-Host "QR Code generation failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 5. Student Static QR Scan Check-in
Write-Host "Step 5: Student Static QR Scan Check-in" -ForegroundColor Yellow
try {
    $checkinBody = @{
        spaceId = "A102"
        spaceName = "A102 Classroom"
        location = "Library 4F"
    } | ConvertTo-Json
    
    $checkinResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/static-checkin" -Method POST -ContentType "application/json" -Body $checkinBody -Headers $studentHeaders
    $checkinJson = $checkinResponse.Content | ConvertFrom-Json
    Write-Host "Static QR scan check-in successful!" -ForegroundColor Green
    Write-Host "Check-in time: $($checkinJson.data.checkInTime)"
    Write-Host "Status: $($checkinJson.data.status)"
} catch {
    $errorContent = ""
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $errorContent = $reader.ReadToEnd()
        $reader.Close()
    }
    Write-Host "Static QR scan check-in failed: $errorContent" -ForegroundColor Red
}

# 6. Verify Check-in Result
Write-Host "Step 6: Verify Check-in Result" -ForegroundColor Yellow
try {
    $verifyResponse = Invoke-WebRequest -Uri "http://localhost:8888/campus/v1/api/reservations/my" -Method GET -Headers $studentHeaders
    $verifyJson = $verifyResponse.Content | ConvertFrom-Json
    $updatedReservation = $verifyJson.data.content | Where-Object { $_.id -eq $reservationId }
    
    if ($updatedReservation -and $updatedReservation.status -eq "CHECKED_IN") {
        Write-Host "Check-in status verification successful!" -ForegroundColor Green
        Write-Host "Reservation status: $($updatedReservation.status)"
        Write-Host "Check-in time: $($updatedReservation.checkInTime)"
    } else {
        Write-Host "Check-in status verification failed" -ForegroundColor Red
    }
} catch {
    Write-Host "Verify check-in result failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "Complete flow test finished!" -ForegroundColor Green

# Frontend Test Guide
Write-Host "Frontend Test Guide:" -ForegroundColor Cyan
Write-Host "1. Admin login: http://localhost:5173/login (admin/123456)"
Write-Host "2. Access QR Code Management: Click user avatar -> QR Code Management"
Write-Host "3. Generate QR code for reservation ID $reservationId"
Write-Host ""
Write-Host "4. Student login: http://localhost:5173/login (student001/123456)"
Write-Host "5. Access My Reservations: http://localhost:5173/reservations"
Write-Host "6. Click 'Scan QR Code' button for reservation ID $reservationId"
Write-Host "7. Allow camera permission and scan static QR code"
Write-Host ""
Write-Host "Static QR Code content: CAMPUS_SPACE_QR|spaceId=A102|spaceName=A102 Classroom|location=Library 4F"
