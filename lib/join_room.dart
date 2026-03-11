import 'package:flutter/material.dart';
import 'colors.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final TextEditingController _usernameController = TextEditingController(text: 'BattleJohn');
  final TextEditingController _roomIdController = TextEditingController(text: '1834');

  @override
  void dispose() {
    _usernameController.dispose();
    _roomIdController.dispose();
    super.dispose();
  }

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
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.black,
                      size: 32,
                    ),
                  ),
                ),
              ),
              
              Expanded(
                child: Center(
                  child: Container(
                    width: 320,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.containerBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'JOIN ROOM',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                        
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'USERNAME',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        TextField(
                          controller: _usernameController,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.gray,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            hintText: 'Enter username',
                            hintStyle: TextStyle(
                              color: AppColors.gray.withOpacity(0.5),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'ROOM ID',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        TextField(
                          controller: _roomIdController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.gray,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            hintText: 'Enter room ID',
                            hintStyle: TextStyle(
                              color: AppColors.gray.withOpacity(0.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        
                        GestureDetector(
                          onTap: () {
                            if (_usernameController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Please enter a username'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            
                            if (_roomIdController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Please enter a room ID'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            
                            Navigator.pushNamed(
                              context,
                              '/lobby',
                              arguments: {
                                'username': _usernameController.text.trim(),
                                'roomId': _roomIdController.text.trim(),
                              },
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'JOIN',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.gray,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}