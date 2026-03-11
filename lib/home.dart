import 'package:flutter/material.dart';
import 'colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.background,
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.containerBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'STACK\nBATTLE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                    height: 1.2,
                    letterSpacing: 2,
                  ),
                ),
              ),
              
              const SizedBox(height: 60),
              
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/create-room');
                },
                child: _buildMenuButton('CREATE ROOM'),
              ),
              
              const SizedBox(height: 24),
              
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/join-room');
                },
                child: _buildMenuButton('JOIN ROOM'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(String text) {
    return Container(
      width: 280,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.containerBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}