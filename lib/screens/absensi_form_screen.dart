import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../utils/device_helper.dart';
import 'success_screen.dart' hide LoadingButton;

class AbsensiFormScreen extends StatefulWidget {
  const AbsensiFormScreen({super.key});
  @override
  State<AbsensiFormScreen> createState() => _AbsensiFormScreenState();
}

class _AbsensiFormScreenState extends State<AbsensiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _nim = TextEditingController();
  final TextEditingController _kelas = TextEditingController();
  final TextEditingController _deviceController =
      TextEditingController(text: 'Memuat...');
  String _jenis = 'Laki-Laki';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDevice();
  }

  Future<void> _loadDevice() async {
    final name = await DeviceHelper.getDeviceName();
    if (!mounted) return;
    _deviceController.text = name;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final att = Attendance(
      nama: _nama.text.trim(),
      nim: _nim.text.trim(),
      kelas: _kelas.text.trim(),
      jenisKelamin: _jenis,
      device: _deviceController.text,
    );

    try {
      await LocalStorageService.saveAttendance(att);
      final res = await ApiService.submitAttendance(att);
      final code = res['statusCode'] ?? 0;
      final body = res['body'];
      final msg = (body is Map && body['message'] != null)
          ? body['message']
          : 'Response $code';

      if (code >= 200 &&
          code < 300 &&
          body is Map &&
          (body['status'] == 'success' || body['status'] == true)) {
        if (!mounted) return;
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    SuccessScreen(message: msg ?? 'Absensi berhasil')));
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool readOnly = false,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildGenderField() {
    return DropdownButtonFormField<String>(
      value: _jenis,
      items: const [
        DropdownMenuItem(value: 'Laki-Laki', child: Text('Laki-Laki')),
        DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
      ],
      onChanged: (v) => setState(() => _jenis = v ?? _jenis),
      decoration: InputDecoration(
        labelText: 'Jenis Kelamin',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      ),
    );
  }

  @override
  void dispose() {
    _nama.dispose();
    _nim.dispose();
    _kelas.dispose();
    _deviceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Form Absensi',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 18, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 6)),
                        ],
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(children: [
                              CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.12),
                                  child: Icon(Icons.person,
                                      size: 32,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: const [
                                      Text('Form Absensi',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                      SizedBox(height: 4),
                                      Text(
                                          'Isi data berikut untuk melakukan absensi',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54)),
                                    ]),
                              )
                            ]),
                            const SizedBox(height: 16),
                            _buildTextFormField(
                              controller: _nama,
                              hint: 'Nama Anda',
                              label: 'Nama',
                              icon: Icons.person,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            _buildTextFormField(
                              controller: _nim,
                              hint: 'Nomor Induk Mahasiswa',
                              keyboardType: TextInputType.number,
                              label: 'NIM',
                              icon: Icons.badge,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            _buildGenderField(),
                            const SizedBox(height: 12),
                            _buildTextFormField(
                              controller: _deviceController,
                              hint: 'Merk dan model device yang digunakan',
                              readOnly: true,
                              label: 'Jenis Device',
                              icon: Icons.devices,
                            ),
                            const SizedBox(height: 12),
                            _buildTextFormField(
                              controller: _kelas,
                              hint: 'Kelas Anda',
                              label: 'Kelas',
                              icon: Icons.class_,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                          ]),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 4),
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text('Kirim Absensi',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      TextButton.icon(
                          onPressed: _loadDevice,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh Device')),
                    ])
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
