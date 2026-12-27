import 'package:material_ui/material_ui.dart';

class _InterestTopic {
  const _InterestTopic({
    required this.label,
    required this.backgroundColor,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final Color backgroundColor;
  final IconData icon;
  final Color iconColor;
}

const List<_InterestTopic> _kInterestTopics = [
  _InterestTopic(
    label: 'Sports',
    backgroundColor: Color(0xFFE8F2DF),
    icon: Icons.sports_soccer_rounded,
    iconColor: Color(0xFF1F5D2A),
  ),
  _InterestTopic(
    label: 'Games',
    backgroundColor: Color(0xFFEEE7FA),
    icon: Icons.sports_esports_rounded,
    iconColor: Color(0xFF4B2B8C),
  ),
  _InterestTopic(
    label: 'Science',
    backgroundColor: Color(0xFFE9EEFF),
    icon: Icons.science_rounded,
    iconColor: Color(0xFF073DD0),
  ),
  _InterestTopic(
    label: 'Technology',
    backgroundColor: Color(0xFFE9EEFF),
    icon: Icons.memory_rounded,
    iconColor: Color(0xFF123763),
  ),
  _InterestTopic(
    label: 'Nature',
    backgroundColor: Color(0xFFE8F2DF),
    icon: Icons.eco_rounded,
    iconColor: Color(0xFF1F6A3B),
  ),
  _InterestTopic(
    label: 'Space',
    backgroundColor: Color(0xFFEEE7FA),
    icon: Icons.rocket_launch_rounded,
    iconColor: Color(0xFF3E297A),
  ),
  _InterestTopic(
    label: 'History',
    backgroundColor: Color(0xFFFFF0DF),
    icon: Icons.account_balance_rounded,
    iconColor: Color(0xFF8C4A12),
  ),
  _InterestTopic(
    label: 'Animals',
    backgroundColor: Color(0xFFE8F2DF),
    icon: Icons.pets_rounded,
    iconColor: Color(0xFF285D2B),
  ),
  _InterestTopic(
    label: 'Entertainment',
    backgroundColor: Color(0xFFFFF0DF),
    icon: Icons.movie_creation_rounded,
    iconColor: Color(0xFF8A3E1A),
  ),
];

/// Opens the V2 Daily GK "Choose your interests" modal bottom sheet.
Future<Set<String>?> showChooseInterestsSheet(
  BuildContext context, {
  Set<String> initialSelected = const {'Science', 'Space'},
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => ChooseInterestsSheet(initialSelected: initialSelected),
  );
}

/// V2 Daily GK Interests bottom sheet matching MagicPath `ChooseInterestsPanel`.
class ChooseInterestsSheet extends StatefulWidget {
  const ChooseInterestsSheet({
    super.key,
    this.initialSelected = const {'Science', 'Space'},
  });

  final Set<String> initialSelected;

  @override
  State<ChooseInterestsSheet> createState() => _ChooseInterestsSheetState();
}

class _ChooseInterestsSheetState extends State<ChooseInterestsSheet> {
  late final Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelected);
  }

  void _toggle(String label) {
    setState(() {
      if (_selected.contains(label)) {
        _selected.remove(label);
      } else {
        _selected.add(label);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFFDF4),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'DAILY GK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.88,
                  color: Color(0xFF073DD0),
                ),
              ),
              Material(
                color: const Color(0xFFE8EFFF),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Color(0xFF101323),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Choose your interests',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: Color(0xFF101323),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick any topics you’d like to explore.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4D566A),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _kInterestTopics.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 58,
            ),
            itemBuilder: (context, index) {
              final topic = _kInterestTopics[index];
              final isSelected = _selected.contains(topic.label);
              return Material(
                color: topic.backgroundColor,
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => _toggle(topic.label),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF073DD0)
                            : const Color(0xFFDEDFD8),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(topic.icon, size: 18, color: topic.iconColor),
                        const SizedBox(height: 4),
                        Text(
                          topic.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                            color: Color(0xFF101323),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_selected),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFCDFA46),
                foregroundColor: const Color(0xFF101323),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'Continue to Daily GK',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
