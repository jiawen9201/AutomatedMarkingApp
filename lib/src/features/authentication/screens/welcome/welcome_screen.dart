// File: welcome_screen.dart
// Entry screen for the authentication flow.
// Displays the logo, welcome text, and navigation buttons to Login and Sign Up screens.

import 'package:flutter/material.dart';
import 'package:automark/src/constants/image_strings.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/authentication/screens/login/login_screen.dart';
import 'package:automark/src/features/authentication/screens/signup/signup_screen.dart';
import 'package:get/get.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: SizedBox(
            height: height * 0.95, // Makes the scrollable content occupy 95% of screen height
            child: Padding(
              padding: const EdgeInsets.all(defaultSize),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Evenly spaces all child widgets vertically
                children: [
                  Hero(
                    tag: 'automark_logo_tag',
                    child: Image.asset(
                      appLogoImage,
                      height: height * 0.35, // Controls logo size
                      fit: BoxFit.contain, // Prevents image stretching
                    ),
                  ),
                  Column(
                    children: [
                      Text(welcomeScreenTitle,
                          style: Theme.of(context).textTheme.displaySmall,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 20),
                      Text(welcomeScreenSubtitle,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Get.to(
                              const LoginScreen(),
                              transition: Transition.rightToLeft,
                            ); // Navigates to LoginScreen with slide animation
                          },
                          child: Text(
                            login.toUpperCase(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Get.to(
                              const SignUpScreen(),
                              transition: Transition.rightToLeft,
                            ); // Navigates to SignUpScreen with slide animation
                          },
                          child: Text(signup.toUpperCase()),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
