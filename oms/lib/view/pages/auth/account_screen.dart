import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/widgets/snackbars.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(onPressed: ()async{
          final res =await _authService.logout();
          if(res == null){
            showAwesomeSnackBar(context, "Logout", "SignOut Succesfull", ContentType.success);
            Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
          }else{
            showAwesomeSnackBar(context, "Logout", "$res", ContentType.failure);
          }
        }, child: Text("Logout"),style: ButtonStyle(backgroundColor: MaterialStateProperty.all(Colors.red)),),
      ),
    );
  }
}