import 'package:flutter/material.dart';

class SortByWithPriceSlider extends StatefulWidget {
  final RangeValues initialRange;
  final Function(RangeValues) onApply;

  const SortByWithPriceSlider({
    super.key,
    required this.initialRange,
    required this.onApply,
  });

  @override
  State<SortByWithPriceSlider> createState() => _SortByWithPriceSliderState();
}

class _SortByWithPriceSliderState extends State<SortByWithPriceSlider> {
  late RangeValues _currentRangeValues;

  @override
  void initState() {
    super.initState();
    _currentRangeValues = widget.initialRange;
  }

  void _showPriceFilterSheet() {
    RangeValues tempRange = _currentRangeValues;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Filter by Price',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff634A3F),
                    ),
                  ),
                  const SizedBox(height: 20),
                  RangeSlider(
                    values: tempRange,
                    min: 0,
                    max: 5000,
                    divisions: 100,
                    labels: RangeLabels(
                      '₹${tempRange.start.round()}',
                      '₹${tempRange.end.round()}',
                    ),
                    activeColor: const Color(0xffD17829),
                    onChanged: (RangeValues values) {
                      setModalState(() {
                        tempRange = values;
                      });
                    },
                  ),
                  Text(
                    '₹${tempRange.start.round()} - ₹${tempRange.end.round()}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xff634A3F),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _currentRangeValues = tempRange;
                      });

                      widget.onApply(tempRange); // pass range back
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffD17829),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Apply Filter',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showPriceFilterSheet,
      child: Row(
        children: const [
          Text(
            'Sort By',
            style: TextStyle(
              fontFamily: 'AvenirLTStd',
              fontSize: 16,
              color: Color(0xff634A3F),
            ),
          ),
          Icon(Icons.arrow_drop_down, size: 30, color: Color(0xff634A3F)),
        ],
      ),
    );
  }
}
