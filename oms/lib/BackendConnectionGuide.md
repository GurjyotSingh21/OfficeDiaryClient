***OMS Shopcardd Server – API Documentation***
**Base URL:** https://omsshopcarddserver-production.up.railway.app/api
*Authentication Overview*
- All protected routes require a **JWT token** in the header:
Authorization: Bearer
- Tokens expire after **1 day**
- First-time users must reset their password before accessing protected routes
---
n Auth Routes
1. **Login** ✅
POST /auth/login
json
{
"email": "user@example.com",
"password": "userPassword"
}
**Responses:**
- n 200 OK ® { token, user }
- n 403 Forbidden ® { resetRequired: true, message: "Password reset required" }
- n 401 Unauthorized ® Invalid credentials
---
2. **First-Time Password Reset** ✅
POST /auth/reset-password/first-login
json
{
"email": "user@example.com",
"currentPassword": "tempPassword",
"newPassword": "newSecurePassword"
}
**Response:**
json
{
"message": "Password updated. Please login again.",
"user": { id, email, role }
}
---
3. **Get Current User** ✅
GET /auth/me
**Headers:** Authorization: Bearer
**Response:**
json
{
"id": 1,
"email": "user@example.com",
"role": "employee"
}
---
4. **Change Password**✅
POST /auth/change-password
**Headers:** Authorization: Bearer
json
{
"oldPassword": "currentPassword",
"newPassword": "newSecurePassword"
}
**Response:**
json
{ "message": "Password changed", "user": { ... } }
---
5. **Admin: Create User** ✅
POST /auth/admin/create-user
**Headers:** Authorization: Bearer
json
{
"name": "New User",
"email": "newuser@example.com",
"role": "employee"
}
**Response:**
json
{
"message": "User created",
"user": { id, email, role, must_reset_password },
"generated_password": "Temp@123"
}
---
n Task Routes
All routes require Authorization: Bearer
---
🔧 1. POST /api/tasks — Create Task ✅
Request:

json
{
  "title": "Prepare monthly report",
  "description": "Compile data from all departments",
  "priority": "High",
  "assignedTo": 27,
  "dueDate": "2025-09-20"
}
Response:

json
{
  "message": "Task created",
  "task": {
    "id": 101,
    "title": "Prepare monthly report",
    "priority": "High",
    "status": "To-Do",
    "assigned_to": 27,
    "assigned_by": 12,
    "assigned_by_name": "Kaushal",
    "due_date": "2025-09-20"
  }
}
---
🔧 2. GET /api/tasks — Get My Tasks (Grouped) ✅
Response:

json
{
  "success": true,
  "data": {
    "todo": [ /* tasks with status 'To-Do' */ ],
    "inProgress": [ /* tasks with status 'In-Progress' */ ],
    "completed": [ /* tasks with status 'Completed' */ ]
  }
}
---
🔧 3. GET /api/tasks/all — Admin: Get All Tasks ✅
Response:

json
{
  "success": true,
  "data": [
    {
      "id": 8,
      "title": "Do task 1",
      "description": "description for task 1",
      "assigned_to": 26,
      "assigned_by": 79,
      "project_id": null,
      "user_id": null,
      "department_id": null,
      "status": "In-Progress",
      "hours_spent": "0",
      "task_date": "2025-09-15T00:00:00.000Z",
      "created_at": "2025-09-15T12:03:58.225Z",
      "priority": "Low",
      "due_date": "2025-09-16T00:00:00.000Z",
      "assigned_to_name": "Jane Doe"
    },,
    {
      "id": 102,
      "title": "Update dashboard",
      "assigned_to_name": "Ravi",
      "status": "Completed",
      "priority": "Medium",
      ...
    }
  ]
}
---
🔧 4. PUT /api/tasks/status — Update Task Status✅  
Request:

json
{
  "taskId": 101,
  "status": "In-Progress"
}
Response:

json
{
  "message": "Task updated",
  "task": {
    "id": 101,
    "status": "In-Progress",
    "completed_at": null
  }
}
If status is changed to Completed, completed_at will be set.
---
🔧 5. POST /api/tasks/log — Submit Daily Log
Request:

json
{
  "taskId": 101,
  "log": "Reviewed department reports and started compiling data."
}
Response:

json
{
  "message": "Log submitted",
  "task": {
    "id": 101,
    "daily_log": "Reviewed department reports and started compiling data."
  }
}
---
🔧 6. GET /api/tasks/todo — Get To-Do Tasks
Response:

json
{
  "success": true,
  "tasks": [
    {
      "id": 101,
      "title": "Prepare monthly report",
      "status": "To-Do",
      "priority": "High"
    }
  ]
}
---
🔧 7. GET /api/tasks/in-progress — Get In-Progress Tasks
Response:

json
{
  "success": true,
  "tasks": [
    {
      "id": 102,
      "title": "Update dashboard",
      "status": "In-Progress",
      "priority": "Medium"
    }
  ]
}
---
🔧 8. GET /api/tasks/completed — Get Completed Tasks
Response:

json
{
  "success": true,
  "tasks": [
    {
      "id": 103,
      "title": "Fix login bug",
      "status": "Completed",
      "completed_at": "2025-09-12T16:45:00.000Z"
    }
  ]
}
---
**Profile Routes**
🧩 1. GET /api/profile ✅
Purpose: Fetch full profile details Auth: ✅ Required

✅ Sample Response
json
{
  "name": "Kaushal",
  "email": "kaushal@example.com",
  "phoneNumber": "9876543210",
  "phoneVerified": true,
  "currentAddress": "Nagpur",
  "permanentAddress": "Pune",
  "photoIdUrl": "https://bucket.supabase.com/user-123/aadhar.jpg",
  "profilePic": "https://bucket.supabase.com/user-123/profile.jpg",
  "milestonePic": "https://bucket.supabase.com/user-123/award.jpg",
  "profileCompleted": true
}
🧩 2. POST /api/profile/complete ✅
Purpose: Submit first-time profile setup Auth: ✅ Required

📝 Sample Request
json
{
  "phoneNumber": "9876543210",
  "currentAddress": "Nagpur",
  "permanentAddress": "Pune",
  "photoIdUrl": "https://bucket.supabase.com/user-123/aadhar.jpg",
  "profilePic": "https://bucket.supabase.com/user-123/profile.jpg"
}
✅ Sample Response
json
{
  "message": "Profile completed successfully"
}
✏ 3. PATCH /api/profile/edit ✅
Purpose: Update phone number, current address, or milestone photo Auth: ✅ Required

📝 Sample Request
json
{
  "phoneNumber": "9876543210",
  "currentAddress": "Nagpur",
  "milestonePic": "https://bucket.supabase.com/user-123/award.jpg"
}
✅ Sample Response
json
{
  "message": "Profile updated",
  "user": {
    "id": "uuid",
    "phoneNumber": "9876543210",
    "currentAddress": "Nagpur",
    "milestonePic": "https://bucket.supabase.com/user-123/award.jpg"
  }
}
🖼 4. PUT /api/profile/upload-pic
Purpose: Upload first profile photo Auth: ✅ Required FormData: file (JPG/PNG, max 2MB)

✅ Sample Response
json
{
  "message": "Profile picture updated",
  "profilePic": "https://bucket.supabase.com/user-123/profile.jpg",
  "user": { ... }
}
🏅 5. PUT /api/profile/upload-milestone
Purpose: Upload milestone photo Auth: ✅ Required FormData: file (JPG/PNG, max 2MB)

✅ Sample Response
json
{
  "message": "Milestone photo uploaded",
  "milestonePic": "https://bucket.supabase.com/user-123/award.jpg",
  "user": { ... }
}
📲 6. POST /api/profile/send-otp ✅
Purpose: Send OTP to phone number Auth: ✅ Required

📝 Sample Request
json
{
  "phoneNumber": "9876543210"
}
✅ Sample Response
json
{
  "message": "OTP sent"
}
🔍 OTP will be logged in backend console for now.

📲 7. POST /api/profile/verify-otp ✅
Purpose: Verify OTP for phone number Auth: ✅ Required

📝 Sample Request
json
{
  "phoneNumber": "9876543210",
  "otp": "834219"
}
✅ Sample Response
json
{
  "message": "Phone verified"
}
---
**Settings Routes**
All routes require Authorization: Bearer
1. **Get Task Assignment Mode**
GET /settings/task-assignment-mode
**Response:**
json
{ "mode": "auto" }
---
2. **Set Task Assignment Mode**
PUT /settings/task-assignment-mode
json
{ "mode": "manual" }
**Response:**
json
{ "message": "Assignment mode updated", "mode": "manual" }
---
**🔒 1. Block Employee** ✅
🔧 Endpoint
Code
POST /api/settings/employee/block/:userId
🔐 Access
Requires admin role

Must include valid JWT token in Authorization header

📥 Request Example
http
POST /api/settings/employee/block/42
Authorization: Bearer <admin_token>
✅ Success Response
json
{
  "success": true,
  "message": "Employee blocked and logged out"
}
❌ Error Responses
json
// If not admin
{
  "success": false,
  "message": "Access denied"
}

// If user already blocked or invalid
{
  "success": false,
  "message": "Failed to block employee"
}
**🗑 2. Delete Employee** ✅
🔧 Endpoint
Code
DELETE /api/settings/employee/:userId
🔐 Access
Requires admin role

Must include valid JWT token in Authorization header

📥 Request Example
http
DELETE /api/settings/employee/42
Authorization: Bearer <admin_token>
✅ Success Response
json
{
  "success": true,
  "message": "Employee deleted successfully"
}
❌ Error Responses
json
// If not admin
{
  "success": false,
  "message": "Access denied"
}

// If user not found or deletion fails
{
  "success": false,
  "message": "Failed to delete employee"
}
🔐 Login Block Behavior
If a blocked user tries to log in:

json
{
  "success": false,
  "message": "Your account is blocked. Please contact admin."
}
---
**Attendance Routes**
All routes require Authorization: Bearer
1. **Check In**✅
POST /attendance/check-in
json
{ "timestamp": "2025-09-01T09:00:00Z" }
**Response:**
json
{ "message": "Checked in", "checkInTime": "..." }
---
2. **Check Out**✅
POST /attendance/check-out
json
{ "timestamp": "2025-09-01T17:00:00Z" }
**Response:**
json
{ "message": "Checked out", "checkOutTime": "..." }
---
3. **Get All Clocked In**✅
GET /attendance/clocked-in Response:
json
[
  { "name": "Aarav Mehta", "email": "aarav@company.com", "checkInTime": "09:15" },
  ...
]
---
4. **Get Worked Hours Summary**
GET /attendance/summary
**Response:**
json
{
"totalHours": 8,
"daysPresent": 20,
"lastCheckIn": "2025-08-31T09:00:00Z"
}
---
5. **Get All Clocked Out**✅
GET /attendance/clocked-out 

**Response:**
json
[
  { "name": "Nisha Kulkarni", "email": "nisha@company.com", "checkOutTime": "17:00" },
  ...
]
---
🟢 Break API Overview
1. POST /api/break/start
# Purpose: Start a break session for the logged-in user.

**Request:**

http
Headers:
Authorization: Bearer <token>
Response:

json
{
  "success": true,
  "message": "Break started",
  "break": {
    "id": 123,
    "user_id": 26,
    "start_time": "2025-09-13T14:30:00.000Z"
  }
}
2. POST /api/break/end
# Purpose: End the current break session.

**Request:**

http
Headers:
Authorization: Bearer <token>
Response:

json
{
  "success": true,
  "message": "Break ended",
  "break": {
    "id": 123,
    "user_id": 26,
    "start_time": "2025-09-13T14:30:00.000Z",
    "end_time": "2025-09-13T14:45:00.000Z",
    "duration_minutes": 15
  }
}
3. GET /api/break/remaining
# Purpose: Show how much break time is left for the day.

**Response:**

json
{
  "success": true,
  "remaining_minutes": 45,
  "daily_limit_minutes": 60
}
4. GET /api/break/history
# Purpose: Fetch all break sessions for the logged-in user (today or full history).

**Response:**

json
{
  "success": true,
  "breaks": [
    {
      "id": 101,
      "start_time": "2025-09-13T10:00:00.000Z",
      "end_time": "2025-09-13T10:15:00.000Z",
      "duration_minutes": 15
    },
    {
      "id": 102,
      "start_time": "2025-09-13T14:30:00.000Z",
      "end_time": "2025-09-13T14:45:00.000Z",
      "duration_minutes": 15
    }
  ]
}
5. GET /api/break/admin/usage
# Purpose: Admin/CEO view of all employee break usage for today.

**Response:**

json
{
  "success": true,
  "usage": [
    {
      "user_id": 26,
      "name": "Kaushal",
      "total_break_minutes": 30,
      "break_sessions": 2
    },
    {
      "user_id": 27,
      "name": "Priya",
      "total_break_minutes": 45,
      "break_sessions": 3
    }
  ]
}
---
n Notes for Flutter Team
- Use http or dio package for API calls
- Store JWT securely using flutter_secure_storage
- Handle 401 and 403 errors gracefully with logout or token refresh prompts
- Always send Content-Type: application/json in headers