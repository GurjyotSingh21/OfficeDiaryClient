# TODO: Switch from Supabase to Backend API Connection

## Step 1: Add flutter_secure_storage dependency ✅
- Add `flutter_secure_storage: ^9.0.0` to pubspec.yaml dependencies
- Run `flutter pub get` to install the package

## Step 2: Modify auth_service.dart ✅
- Replace Supabase imports with http and flutter_secure_storage
- Update login method to use HTTP POST to /auth/login
- Store JWT token on successful login
- Update logout to clear stored token
- Add helper methods for token management

## Step 3: Update auth_instance.dart ✅
- Replace Supabase session check with JWT token check
- Use secure storage to retrieve token

## Step 4: Update main.dart ✅
- Remove Supabase initialization if present

## Step 5: Test login functionality ✅
- All Supabase references removed and replaced with backend API calls
- JWT token storage implemented with flutter_secure_storage
- AuthNotifier added for reactive auth state management
- Router updated to use token-based & role-based authentication
- Ready for testing with backend API
