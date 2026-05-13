import 'package:flutter/material.dart';

class SkillRatingSlider extends StatelessWidget {
  final String skillName;
  final int rating;
  final ValueChanged<int> onRatingChanged;

  const SkillRatingSlider({
    super.key,
    required this.skillName,
    required this.rating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    const Color brandColor = Color(0xFF1A3958);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                skillName,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              Text(
                '$rating/10',
                style: const TextStyle(
                  color: brandColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Slider(
            value: rating.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            activeColor: brandColor,
            inactiveColor: brandColor.withValues(alpha: 0.2),
            label: rating.toString(),
            onChanged: (double value) {
              onRatingChanged(value.round());
            },
          ),
        ],
      ),
    );
  }
}
