import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agora_demo/features/video_call/presentation/pages/simple_video_call_screen.dart';
import 'package:agora_demo/features/user_list/presentation/pages/user_list_screen.dart';
import 'package:agora_demo/features/user_list/presentation/bloc/user_list_cubit.dart';
import '../../../../shared/theme/app_theme.dart';

class MeetingListScreen extends StatelessWidget {
  const MeetingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Chat'),
        backgroundColor: AppTheme.blueColor,
        foregroundColor: AppTheme.whiteColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => BlocProvider(
                        create: (context) => UserListCubit(),
                        child: const UserListScreen(),
                      ),
                ),
              );
            },
            tooltip: 'View Users',
          ),
        ],
      ),
      body: const MeetingListContent(),
    );
  }
}

class MeetingListContent extends StatelessWidget {
  const MeetingListContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Welcome section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.blueColor,
                  AppTheme.blueColor.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.video_call,
                  size: 64,
                  color: AppTheme.whiteColor,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Welcome to Video Chat',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.whiteColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Join the demo meeting room to start video calling',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.whiteColor.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Single meeting room card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.whiteColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.greyColor.withValues(alpha: 0.1),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.blueColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.meeting_room,
                        color: AppTheme.blueColor,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Demo Meeting Room',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.greyColor,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Join this room to test video calling',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.greyColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _joinDemoMeeting(context),
                    icon: const Icon(
                      Icons.video_call,
                      color: AppTheme.whiteColor,
                    ),
                    label: const Text(
                      'Join Meeting',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.whiteColor,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.blueColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _joinDemoMeeting(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => const SimpleVideoCallScreen(
              channelName: 'demo_room_1',
              meetingTitle: 'Demo Meeting Room',
              userName: 'Demo User',
            ),
      ),
    );
  }
}
