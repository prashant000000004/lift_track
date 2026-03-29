// lib/screens/onboarding/onboarding_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _nameCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  int _currentPage = 0;
  String _selectedUnit = 'kg';

  @override
  void dispose() {
    _pageController.dispose();
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress dots
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                physics: const NeverScrollableScrollPhysics(),
                children: [_welcomePage(), _profilePage(), _unitsPage()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcomePage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.fitness_center, color: Colors.white, size: 56),
          ),
          const SizedBox(height: 32),
          const Text('Welcome to\nLiftTrack', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
          const SizedBox(height: 16),
          Text('Track your workouts, crush PRs,\nand watch your progress grow.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[500], height: 1.5)),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _pageController.nextPage(
                duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
              ),
              child: const Text('GET STARTED'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profilePage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_outline, size: 64, color: AppColors.primary),
          const SizedBox(height: 24),
          const Text('Your Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Tell us a bit about yourself', style: TextStyle(color: Colors.grey[500])),
          const SizedBox(height: 32),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Your Name', prefixIcon: Icon(Icons.badge_outlined)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _weightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Body Weight (optional)', prefixIcon: Icon(Icons.monitor_weight_outlined)),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter your name'), backgroundColor: AppColors.error),
                  );
                  return;
                }
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
                );
              },
              child: const Text('CONTINUE'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _unitsPage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.scale_outlined, size: 64, color: AppColors.primary),
          const SizedBox(height: 24),
          const Text('Weight Units', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Choose your preferred unit', style: TextStyle(color: Colors.grey[500])),
          const SizedBox(height: 32),
          Row(children: [
            Expanded(child: _unitCard('kg', 'Kilograms', Icons.straighten)),
            const SizedBox(width: 16),
            Expanded(child: _unitCard('lbs', 'Pounds', Icons.straighten)),
          ]),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _finish,
              child: const Text('LET\'S GO! 💪'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _unitCard(String unit, String label, IconData icon) {
    final selected = _selectedUnit == unit;
    return GestureDetector(
      onTap: () => setState(() => _selectedUnit = unit),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.1) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent, width: 2,
          ),
        ),
        child: Column(children: [
          Text(unit.toUpperCase(), style: TextStyle(
            fontSize: 28, fontWeight: FontWeight.w800,
            color: selected ? AppColors.primary : Colors.grey,
          )),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(
            color: selected ? AppColors.primary : Colors.grey, fontSize: 13,
          )),
        ]),
      ),
    );
  }

  Future<void> _finish() async {
    final settingsProv = context.read<SettingsProvider>();
    final userProv = context.read<UserProvider>();

    await settingsProv.setWeightUnit(_selectedUnit);

    final bw = double.tryParse(_weightCtrl.text);
    final name = _nameCtrl.text.trim().isEmpty ? 'Athlete' : _nameCtrl.text.trim();
    final user = await userProv.createUser(name, bodyWeight: bw);
    await userProv.setActiveUser(user);

    if (bw != null) {
      await userProv.logBodyWeight(user.id, bw);
    }

    await settingsProv.completeOnboarding();
    widget.onComplete();
  }
}
