import 'package:flutter/material.dart';

class HalamanFormMahasiswa extends StatefulWidget {
  const HalamanFormMahasiswa({super.key});

  @override
  State<HalamanFormMahasiswa> createState() => _HalamanFormMahasiswaState();
}

class _HalamanFormMahasiswaState extends State<HalamanFormMahasiswa> {
  // --- 1. Variable & Controller (Logic Area) ---
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _hpController = TextEditingController();

  String? _jurusan;
  double _semester = 1.0;
  bool _setuju = false;

  // Data Hobi
  final List<String> _listHobi = ['Membaca', 'Olahraga', 'Coding', 'Memancing'];
  final List<String> _hobiTerpilih = [];

  // Variabel Stepper
  int _currentStep = 0;

  // Data Jurusan dengan Icon
  final List<Map<String, dynamic>> _listJurusan = [
    {'nama': 'Kimia', 'icon': Icons.science},
    {'nama': 'Sistem Informasi', 'icon': Icons.computer},
    {'nama': 'Fisika', 'icon': Icons.wb_sunny},
    {'nama': 'Teknik Informatika', 'icon': Icons.code},
    {'nama': 'Arsitektur', 'icon': Icons.architecture},
  ];

  // Icon untuk hobi
  final Map<String, IconData> _iconHobi = {
    'Membaca': Icons.menu_book,
    'Olahraga': Icons.fitness_center,
    'Coding': Icons.code,
    'Memancing': Icons.phishing,
  };

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _hpController.dispose();
    super.dispose();
  }

  // --- 2. UI Build Area ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.purple.shade50,
              Colors.pink.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Form(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  key: _formKey,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.light(
                        primary: Colors.blue.shade400,
                      ),
                    ),
                    child: Stepper(
                      type: StepperType.vertical,
                      currentStep: _currentStep,
                      onStepContinue: _handleContinue,
                      onStepCancel: _handleCancel,
                      controlsBuilder: (context, details) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Row(
                            children: [
                              if (details.stepIndex > 0)
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: details.onStepCancel,
                                    icon: const Icon(Icons.arrow_back),
                                    label: const Text('Kembali'),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      side: BorderSide(
                                        color: Colors.blue.shade400,
                                      ),
                                      foregroundColor: Colors.blue.shade400,
                                    ),
                                  ),
                                ),
                              if (details.stepIndex > 0)
                                const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
                                  onPressed: details.onStepContinue,
                                  icon: Icon(
                                    details.stepIndex == 2
                                        ? Icons.check
                                        : Icons.arrow_forward,
                                  ),
                                  label: Text(
                                    details.stepIndex == 2
                                        ? 'Simpan'
                                        : 'Lanjut',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    backgroundColor: Colors.blue.shade400,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      steps: [
                        _buildStepIdentitas(),
                        _buildStepAkademik(),
                        _buildStepPersetujuan(),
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

  // --- 3. Helper Methods & Logic ---

  void _handleContinue() {
    bool isLastStep = (_currentStep == 2);
    if (isLastStep) {
      if (_formKey.currentState!.validate()) {
        if (_hobiTerpilih.isEmpty) {
          _showMsg('Pilih minimal satu hobi!', isError: true);
          return;
        }
        if (!_setuju) {
          _showMsg('Anda harus menyetujui syarat & ketentuan!', isError: true);
          return;
        }
        _showSuccessDialog();
      }
    } else {
      setState(() => _currentStep += 1);
    }
  }

  void _handleCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  void _resetForm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 10),
            Text('Reset Form'),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin mereset semua data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _formKey.currentState!.reset();
              _namaController.clear();
              _emailController.clear();
              _hpController.clear();
              setState(() {
                _jurusan = null;
                _semester = 1.0;
                _hobiTerpilih.clear();
                _setuju = false;
                _currentStep = 0;
              });
              _showMsg('Form berhasil direset', isError: false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showMsg(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade400 : Colors.green.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 60,
                color: Colors.green.shade400,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Data Berhasil Disimpan!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Terima kasih ${_namaController.text}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('OK'),
            ),
          ),
        ],
      ),
    );
  }

  // --- 4. UI Components ---

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.purple.shade400],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.school, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Form Validasi',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Mahasiswa Baru',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetForm,
            tooltip: 'Reset Form',
            style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue.shade400),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: validator,
    );
  }

  // --- 5. Step Builders ---

  Step _buildStepIdentitas() {
    return Step(
      title: const Text(
        'Identitas Diri',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: const Text('Lengkapi data pribadi Anda'),
      isActive: _currentStep >= 0,
      state: _currentStep > 0 ? StepState.complete : StepState.indexed,
      content: Card(
        elevation: 4,
        shadowColor: Colors.blue.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              _buildModernTextField(
                controller: _namaController,
                label: 'Nama Lengkap',
                icon: Icons.person_outline,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Nama wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              _buildModernTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Email wajib diisi';
                  if (!value.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildModernTextField(
                controller: _hpController,
                label: 'Nomor HP',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Nomor HP wajib diisi';
                  if (!RegExp(r'^[0-9]+$').hasMatch(value))
                    return 'Hanya boleh angka';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Step _buildStepAkademik() {
    return Step(
      title: const Text(
        'Data Akademik',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: const Text('Informasi akademik Anda'),
      isActive: _currentStep >= 1,
      state: _currentStep > 1 ? StepState.complete : StepState.indexed,
      content: Card(
        elevation: 4,
        shadowColor: Colors.blue.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Pilih Jurusan',
                  prefixIcon: Icon(
                    Icons.school_outlined,
                    color: Colors.blue.shade400,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.blue.shade400,
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                value: _jurusan,
                items: _listJurusan.map((jurusan) {
                  return DropdownMenuItem<String>(
                    value: jurusan['nama'] as String,
                    child: Row(
                      children: [
                        Icon(
                          jurusan['icon'] as IconData,
                          size: 20,
                          color: Colors.blue.shade400,
                        ),
                        const SizedBox(width: 10),
                        Text(jurusan['nama'] as String),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _jurusan = v),
                validator: (v) => v == null ? 'Jurusan wajib dipilih' : null,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Semester',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade400,
                                Colors.purple.shade400,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_semester.round()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _semester,
                      min: 1,
                      max: 8,
                      divisions: 7,
                      activeColor: Colors.blue.shade400,
                      inactiveColor: Colors.grey.shade300,
                      onChanged: (v) => setState(() => _semester = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 8),
                        const Text(
                          'Hobi (Pilih minimal 1)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._listHobi.map((hobi) {
                      return CheckboxListTile(
                        title: Row(
                          children: [
                            Icon(
                              _iconHobi[hobi],
                              size: 20,
                              color: Colors.purple.shade400,
                            ),
                            const SizedBox(width: 10),
                            Text(hobi),
                          ],
                        ),
                        value: _hobiTerpilih.contains(hobi),
                        onChanged: (bool? selected) {
                          setState(() {
                            if (selected == true) {
                              _hobiTerpilih.add(hobi);
                            } else {
                              _hobiTerpilih.remove(hobi);
                            }
                          });
                        },
                        activeColor: Colors.purple.shade400,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: EdgeInsets.zero,
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Step _buildStepPersetujuan() {
    return Step(
      title: const Text(
        'Persetujuan',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: const Text('Review dan konfirmasi data'),
      isActive: _currentStep >= 2,
      state: StepState.indexed,
      content: Card(
        elevation: 4,
        shadowColor: Colors.blue.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 50,
                      color: Colors.blue.shade400,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Ringkasan Data Anda',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildSummaryItem(
                      Icons.person,
                      'Nama',
                      _namaController.text,
                    ),
                    _buildSummaryItem(
                      Icons.email,
                      'Email',
                      _emailController.text,
                    ),
                    _buildSummaryItem(Icons.phone, 'HP', _hpController.text),
                    _buildSummaryItem(Icons.school, 'Jurusan', _jurusan ?? '-'),
                    _buildSummaryItem(
                      Icons.calendar_today,
                      'Semester',
                      '${_semester.round()}',
                    ),
                    _buildSummaryItem(
                      Icons.favorite,
                      'Hobi',
                      _hobiTerpilih.isEmpty ? '-' : _hobiTerpilih.join(', '),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: _setuju ? Colors.green.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _setuju
                        ? Colors.green.shade200
                        : Colors.orange.shade200,
                  ),
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Saya menyetujui syarat & ketentuan',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: !_setuju
                      ? const Text(
                          'Wajib disetujui untuk melanjutkan',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        )
                      : null,
                  value: _setuju,
                  activeColor: Colors.green.shade400,
                  onChanged: (v) => setState(() => _setuju = v),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue.shade400),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(color: Colors.grey.shade700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
