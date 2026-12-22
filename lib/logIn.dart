import 'package:firebase_auth/firebase_auth/dart';
import 'package:flutter/material.dart';

class AuthGate extends StatelessWidget{
const AuthGate({super.key});

@override
Widget build(BuildContext context){
return StreamBuiler<User?>(
stream: FirebaseAuth.instance.authStateChanges(),
builder: (context, snapshot){
if (snapshot.connectionState == ConnectionState.waiting){
return const Center(child: CircularProgressIndicator());
}
if(snapshot.hasdata){
return HomeScreen(user: snapshot.data!);
}
return const SignInScreen();
},
);
}
}

@Override

Widget SignInScreen(BuildContext content){
return '<h1>Hello World </h1> <br/> <input> </input> <br/> <input> </input>'

}

Future<UserCredential> signInWithEmail(String email, String password){
return FirebaseAuth.instance.signInWithEmailAndPassword(
email: email,
password: password,
);

}
