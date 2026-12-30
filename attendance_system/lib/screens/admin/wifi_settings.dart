
import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../shared/ams_screen.dart';

class WifiSettings extends StatefulWidget {
 const WifiSettings({super.key});

 @override
 State<WifiSettings> createState() => _WifiSettingsState();
}

class _WifiSettingsState extends State<WifiSettings> {
 final AdminService _api = AdminService();

 final _ssid = TextEditingController();
 final _gateway = TextEditingController();
 final _subnet = TextEditingController();

 bool _loading = true;
 bool _saving = false;
 bool _configured = false;

 String _savedSsid = '';
 String _savedGateway = '';
 String _savedSubnet = '';

 @override
 void initState() {
  super.initState();
  _loadSettings();
 }

 @override
 void dispose() {
  _ssid.dispose();
  _gateway.dispose();
  _subnet.dispose();
  super.dispose();
 }

 Future<void> _loadSettings() async {
  setState(() => _loading = true);

  try {
   final result = await _api.getWifiSettings();

   if (result['configured'] == true) {
    final settings = Map<String, dynamic>.from(
     result['settings'],
    );

    _savedSsid =
        settings['authorized_wifi_ssid']?.toString() ?? '';

    _savedGateway =
        settings['gateway_ip']?.toString() ?? '';

    _savedSubnet =
        settings['subnet_mask']?.toString() ?? '';

    _ssid.text = _savedSsid;
    _gateway.text = _savedGateway;
    _subnet.text = _savedSubnet;

    _configured = true;
   } else {
    _configured = false;

    _ssid.clear();
    _gateway.clear();
    _subnet.clear();
   }
  } catch (e) {
   if (mounted) {
    _showMessage('Could not load Wi-Fi settings: $e');
   }
  } finally {
   if (mounted) {
    setState(() => _loading = false);
   }
  }
 }

 void _resetFields() {
  _ssid.text = _savedSsid;
  _gateway.text = _savedGateway;
  _subnet.text = _savedSubnet;
 }

 Future<void> _saveSettings() async {
  if (_ssid.text.trim().isEmpty ||
      _gateway.text.trim().isEmpty ||
      _subnet.text.trim().isEmpty) {
   _showMessage('Please fill in all Wi-Fi settings.');
   return;
  }

  setState(() => _saving = true);

  try {
   final result = await _api.saveWifiSettings(
    ssid: _ssid.text.trim(),
    gatewayIp: _gateway.text.trim(),
    subnetMask: _subnet.text.trim(),
   );

   _savedSsid = _ssid.text.trim();
   _savedGateway = _gateway.text.trim();
   _savedSubnet = _subnet.text.trim();

   _configured = true;

   if (mounted) {
    setState(() {});
    _showMessage(
     result['message']?.toString() ??
         'Wi-Fi settings saved successfully.',
    );
   }
  } catch (e) {
   if (mounted) {
    _showMessage('Could not save Wi-Fi settings: $e');
   }
  } finally {
   if (mounted) {
    setState(() => _saving = false);
   }
  }
 }

 void _showMessage(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
   SnackBar(content: Text(message)),
  );
 }

 Widget _field({
  required String label,
  required String hint,
  required TextEditingController controller,
  required IconData icon,
 }) {
  return Padding(
   padding: const EdgeInsets.only(bottom: 18),
   child: TextField(
    controller: controller,
    decoration: InputDecoration(
     labelText: label,
     hintText: hint,
     prefixIcon: Icon(icon),
     border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
     ),
    ),
   ),
  );
 }

 @override
 Widget build(BuildContext context) {
  return AmsScreen(
   title: 'Wi-Fi Settings',
   child: _loading
       ? const Center(child: CircularProgressIndicator())
       : ListView(
    padding: const EdgeInsets.all(16),
    children: [
     const Text(
      'Configure Authorized Campus Wi-Fi',
      style: TextStyle(
       fontSize: 20,
       fontWeight: FontWeight.bold,
       color: amsNavy,
      ),
     ),
     const SizedBox(height: 6),
     const Text(
      'These global settings are used for student '
          'attendance verification.',
      style: TextStyle(color: amsMuted),
     ),
     const SizedBox(height: 20),

     AmsCard(
      child: Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
        const Text(
         'Update Wi-Fi Configuration',
         style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: amsNavy,
         ),
        ),
        const SizedBox(height: 20),

        _field(
         label: 'Authorized Wi-Fi SSID',
         hint: 'e.g. jg_university',
         controller: _ssid,
         icon: Icons.wifi,
        ),

        _field(
         label: 'Gateway IP',
         hint: 'e.g. 192.168.1.1',
         controller: _gateway,
         icon: Icons.router,
        ),

        _field(
         label: 'Subnet Mask',
         hint: 'e.g. 255.255.255.0',
         controller: _subnet,
         icon: Icons.lan,
        ),

        Row(
         children: [
          OutlinedButton.icon(
           onPressed: _saving ? null : _resetFields,
           icon: const Icon(Icons.refresh),
           label: const Text('Reset'),
          ),
          const Spacer(),
          FilledButton.icon(
           onPressed:
           _saving ? null : _saveSettings,
           icon: const Icon(Icons.save),
           label: Text(
            _saving
                ? 'Saving...'
                : 'Save Changes',
           ),
          ),
         ],
        ),
       ],
      ),
     ),

     AmsCard(
      child: Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
        Row(
         children: [
          const Icon(
           Icons.verified,
           color: Colors.green,
          ),
          const SizedBox(width: 10),
          const Expanded(
           child: Text(
            'Current Configuration',
            style: TextStyle(
             fontSize: 17,
             fontWeight: FontWeight.bold,
             color: amsNavy,
            ),
           ),
          ),
         ],
        ),
        const Divider(height: 25),

        if (_configured) ...[
         _detail('Authorized SSID', _savedSsid),
         _detail('Gateway IP', _savedGateway),
         _detail('Subnet Mask', _savedSubnet),
         const SizedBox(height: 12),
         const Text(
          'Wi-Fi settings are configured. '
              'They remain saved until an Admin '
              'changes them.',
          style: TextStyle(color: Colors.green),
         ),
        ] else ...[
         const Text(
          'College Wi-Fi is not configured yet. '
              'Please save the campus network details.',
          style: TextStyle(color: Colors.orange),
         ),
        ],
       ],
      ),
     ),
    ],
   ),
  );
 }

 Widget _detail(String label, String value) {
  return Padding(
   padding: const EdgeInsets.symmetric(vertical: 9),
   child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
     Text(label, style: const TextStyle(color: amsMuted)),
     const SizedBox(height: 4),
     Text(
      value,
      style: const TextStyle(
       fontSize: 16,
       fontWeight: FontWeight.w600,
       color: amsNavy,
      ),
     ),
    ],
   ),
  );
 }
}
