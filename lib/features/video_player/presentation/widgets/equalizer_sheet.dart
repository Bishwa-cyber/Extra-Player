import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
class EqualizerSheet extends StatefulWidget {
  final Player player;
  const EqualizerSheet({super.key, required this.player});
  @override
  State<EqualizerSheet> createState() => _EqualizerSheetState();
}
class _EqualizerSheetState extends State<EqualizerSheet> {
  bool _isEnabled = true;
  String _selectedReverb = 'None';
  double _bassBoost = 0.0;
  String _selectedPreset = "Custom";
  Map<int, double> _gains = {
    60: 0.0,
    230: 0.0,
    910: 0.0,
    3600: 0.0,
    14000: 0.0,
  };
  final List<String> _reverbs = ['None', 'Small Room', 'Large Hall', 'Stadium', 'Cathedral'];
  final Map<String, Map<int, double>> _presets = {
    "Normal":    {60: 0.0, 230: 0.0, 910: 0.0, 3600: 0.0, 14000: 0.0},
    "Classical": {60: 5.0, 230: 3.0, 910: -2.0, 3600: 4.0, 14000: 4.0},
    "Dance":     {60: 6.0, 230: 0.0, 910: 2.0, 3600: 4.0, 14000: 1.0},
    "Flat":      {60: 0.0, 230: 0.0, 910: 0.0, 3600: 0.0, 14000: 0.0},
    "Rock":      {60: 5.0, 230: 3.0, 910: -1.0, 3600: 3.0, 14000: 5.0},
    "Pop":       {60: -2.0, 230: -1.0, 910: 5.0, 3600: 4.0, 14000: -2.0},
    "Heavy Metal":{60: 4.0, 230: 0.0, 910: 9.0, 3600: -3.0, 14000: 1.0},
    "Jazz":      {60: 4.0, 230: 2.0, 910: -2.0, 3600: 2.0, 14000: 5.0},
    "Custom":    {60: 0.0, 230: 0.0, 910: 0.0, 3600: 0.0, 14000: 0.0},
  };
  @override
  void initState() {
    super.initState();
  }
  void _applyEqualizer() {
    final platform = widget.player.platform as dynamic;
    if (!_isEnabled) {
      platform?.setProperty('af', '');
      return;
    }
    List<String> filters = [];
    _gains.forEach((freq, gain) {
      if (gain != 0) {
        filters.add('equalizer=f=$freq:width_type=o:width=2:g=$gain');
      }
    });
    if (_bassBoost > 0) {
      filters.add('bass=g=${_bassBoost * 0.2}');
    }
    if (_selectedReverb != 'None') {
      if (_selectedReverb == 'Small Room') filters.add('aecho=0.8:0.88:60:0.4');
      if (_selectedReverb == 'Large Hall') filters.add('aecho=0.8:0.9:1000:0.3');
      if (_selectedReverb == 'Stadium') filters.add('aecho=0.8:0.9:2000:0.5');
      if (_selectedReverb == 'Cathedral') filters.add('aecho=0.8:0.9:4000:0.8');
    }
    final filterString = filters.join(',');
    try {
      platform?.setProperty('af', filterString);
    } catch (e) {
      debugPrint("Error setting equalizer: $e");
    }
  }
  void _onPresetSelected(String presetName) {
    setState(() {
      _selectedPreset = presetName;
      if (presetName != "Custom") {
        _gains = Map.of(_presets[presetName]!);
      }
    });
    _applyEqualizer();
  }
  void _onSliderChanged(int freq, double value) {
    setState(() {
      _gains[freq] = value;
      _selectedPreset = "Custom";
    });
    _applyEqualizer();
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final txtColor = isDark ? Colors.white : Colors.black;
    return Container(
      height: 550,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Equalizer", style: TextStyle(color: txtColor, fontSize: 22, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Text(_isEnabled ? "On" : "Off", style: TextStyle(color: txtColor)),
                  Switch(
                    value: _isEnabled,
                    activeColor: Colors.blueAccent,
                    onChanged: (v) {
                      setState(() => _isEnabled = v);
                      _applyEqualizer();
                    },
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _presets.keys.where((k) => k != "Custom").map((preset) {
                final isSelected = _selectedPreset == preset;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: FilterChip(
                    label: Text(preset),
                    selected: isSelected,
                    selectedColor: Colors.blueAccent,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : txtColor,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                    ),
                    backgroundColor: isDark ? Colors.black26 : Colors.grey[200],
                    checkmarkColor: Colors.white,
                    onSelected: _isEnabled ? (_) => _onPresetSelected(preset) : null,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _gains.entries.map((entry) {
                return Column(
                  children: [
                    Text("${entry.value.toInt()} dB", style: TextStyle(color: Colors.grey, fontSize: 10)),
                    Expanded(
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                          ),
                          child: Slider(
                            value: entry.value,
                            min: -15,
                            max: 15,
                            activeColor: _selectedPreset == "Custom" ? Colors.orangeAccent : Colors.blueAccent,
                            inactiveColor: Colors.grey.withOpacity(0.3),
                            onChanged: _isEnabled ? (v) => _onSliderChanged(entry.key, v) : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      entry.key >= 1000 ? "${entry.key / 1000} kHz" : "${entry.key} Hz",
                      style: TextStyle(color: txtColor, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Reverb", style: TextStyle(color: txtColor, fontWeight: FontWeight.bold)),
                    DropdownButton<String>(
                      value: _selectedReverb,
                      dropdownColor: bgColor,
                      isExpanded: true,
                      underline: Container(height: 1, color: Colors.blueAccent),
                      items: _reverbs.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value, style: TextStyle(color: txtColor)),
                        );
                      }).toList(),
                      onChanged: _isEnabled ? (v) {
                        setState(() => _selectedReverb = v!);
                        _applyEqualizer();
                      } : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Bass Boost", style: TextStyle(color: txtColor, fontWeight: FontWeight.bold)),
                        Text("${_bassBoost.toInt()}%", style: const TextStyle(color: Colors.blueAccent)),
                      ],
                    ),
                    Slider(
                      value: _bassBoost,
                      min: 0,
                      max: 100,
                      activeColor: Colors.blueAccent,
                      onChanged: _isEnabled ? (v) {
                        setState(() => _bassBoost = v);
                        _applyEqualizer();
                      } : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}