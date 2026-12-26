import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/application_model.dart';
import '../controller/applications_cubit.dart';

class ApplyJobView extends StatefulWidget {
  final int jobId;

  const ApplyJobView({super.key, required this.jobId});

  @override
  State<ApplyJobView> createState() => _ApplyJobViewState();
}

class _ApplyJobViewState extends State<ApplyJobView> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _coverLetterController = TextEditingController();
  final _linkedInController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();

  String _countryCode = '+20';
  String _yearsOfExperience = '0-1 year';
  String _currency = 'EGP';
  String _availability = 'Immediately';
  String _workAuthorization = 'Yes';

  File? _selectedCv;
  bool _isUploadingCv = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _coverLetterController.dispose();
    _linkedInController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _pickCv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null || result.files.single.path == null) {
      return;
    }

    setState(() {
      _selectedCv = File(result.files.single.path!);
    });
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCv == null) {
      return;
    }

    final salary = double.tryParse(_salaryController.text.trim());

    if (salary == null) {
      return;
    }

    try {
      setState(() {
        _isUploadingCv = true;
      });

      final cvUrl = await context.read<ApplicationsCubit>().uploadCv(
        _selectedCv!,
      );

      final application = ApplicationModel(
        jobId: widget.jobId,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        countryCode: _countryCode,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        coverLetter: _coverLetterController.text.trim(),
        cvFile: _selectedCv!,
        cvUrl: cvUrl,
        linkedInUrl: _linkedInController.text.trim().isEmpty
            ? null
            : _linkedInController.text.trim(),
        yearsOfExperience: _yearsOfExperience,
        currentLocation: _locationController.text.trim(),
        expectedSalary: salary,
        currency: _currency,
        availability: _availability,
        workAuthorization: _workAuthorization,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isUploadingCv = false;
      });

      context.read<ApplicationsCubit>().createApplication(application);
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isUploadingCv = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to upload CV.\n$e')));
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    final email = value.trim();

    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email';
    }

    return null;
  }

  String? _salaryValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    if (double.tryParse(value.trim()) == null) {
      return 'Enter a valid salary';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ApplicationsCubit, ApplicationsState>(
      listener: (context, state) {
        if (state is ApplicationCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Application submitted successfully.'),
            ),
          );

          Navigator.pop(context);
        }

        if (state is ApplicationsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to submit application.\n'
                '${state.message}',
              ),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text('Apply for Job'),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Application Form',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Please complete all required fields.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(context, 'Personal Information'),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: _textField(
                          controller: _firstNameController,
                          label: 'First Name',
                          validator: _requiredValidator,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _textField(
                          controller: _lastNameController,
                          label: 'Last Name',
                          validator: _requiredValidator,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 115,
                        child: DropdownButtonFormField<String>(
                          initialValue: _countryCode,
                          decoration: const InputDecoration(labelText: 'Code'),
                          items: const [
                            DropdownMenuItem(value: '+20', child: Text('+20')),
                            DropdownMenuItem(
                              value: '+971',
                              child: Text('+971'),
                            ),
                            DropdownMenuItem(
                              value: '+966',
                              child: Text('+966'),
                            ),
                            DropdownMenuItem(
                              value: '+974',
                              child: Text('+974'),
                            ),
                            DropdownMenuItem(
                              value: '+965',
                              child: Text('+965'),
                            ),
                            DropdownMenuItem(
                              value: '+962',
                              child: Text('+962'),
                            ),
                            DropdownMenuItem(value: '+44', child: Text('+44')),
                            DropdownMenuItem(value: '+1', child: Text('+1')),
                            DropdownMenuItem(value: '+49', child: Text('+49')),
                            DropdownMenuItem(value: '+33', child: Text('+33')),
                          ],
                          onChanged: (value) {
                            if (value == null) {
                              return;
                            }

                            setState(() {
                              _countryCode = value;
                            });
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _textField(
                          controller: _phoneController,
                          label: 'Phone',
                          keyboardType: TextInputType.phone,
                          validator: _requiredValidator,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _textField(
                    controller: _emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: _emailValidator,
                  ),

                  const SizedBox(height: 16),

                  _textField(
                    controller: _locationController,
                    label: 'Current Location',
                    hint: 'e.g. Cairo, Egypt',
                    validator: _requiredValidator,
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: _yearsOfExperience,
                    decoration: const InputDecoration(
                      labelText: 'Years of Experience',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: '0-1 year',
                        child: Text('0-1 year'),
                      ),
                      DropdownMenuItem(
                        value: '1-2 years',
                        child: Text('1-2 years'),
                      ),
                      DropdownMenuItem(
                        value: '2-5 years',
                        child: Text('2-5 years'),
                      ),
                      DropdownMenuItem(
                        value: '5-10 years',
                        child: Text('5-10 years'),
                      ),
                      DropdownMenuItem(
                        value: '10+ years',
                        child: Text('10+ years'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      setState(() {
                        _yearsOfExperience = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _textField(
                          controller: _salaryController,
                          label: 'Expected Salary',
                          keyboardType: TextInputType.number,
                          validator: _salaryValidator,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 110,
                        child: DropdownButtonFormField<String>(
                          initialValue: _currency,
                          decoration: const InputDecoration(
                            labelText: 'Currency',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'EGP', child: Text('EGP')),
                            DropdownMenuItem(value: 'USD', child: Text('USD')),
                            DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                            DropdownMenuItem(value: 'GBP', child: Text('GBP')),
                          ],
                          onChanged: (value) {
                            if (value == null) {
                              return;
                            }

                            setState(() {
                              _currency = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: _availability,
                    decoration: const InputDecoration(
                      labelText: 'Availability',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Immediately',
                        child: Text('Immediately'),
                      ),
                      DropdownMenuItem(
                        value: 'Within 2 weeks',
                        child: Text('Within 2 weeks'),
                      ),
                      DropdownMenuItem(
                        value: 'Within 1 month',
                        child: Text('Within 1 month'),
                      ),
                      DropdownMenuItem(
                        value: 'More than 1 month',
                        child: Text('More than 1 month'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      setState(() {
                        _availability = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: _workAuthorization,
                    decoration: const InputDecoration(
                      labelText: 'Work Authorization',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Yes', child: Text('Yes')),
                      DropdownMenuItem(value: 'No', child: Text('No')),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      setState(() {
                        _workAuthorization = value;
                      });
                    },
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(context, 'Documents'),

                  const SizedBox(height: 16),

                  // =========================
                  // CV PDF
                  // =========================
                  Text(
                    'CV (PDF)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _isUploadingCv ? null : _pickCv,
                      icon: const Icon(Icons.upload_file),
                      label: Text(
                        _selectedCv == null ? 'Upload CV PDF' : 'Change CV',
                      ),
                    ),
                  ),

                  if (_selectedCv != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.picture_as_pdf, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedCv!.path
                                .split(Platform.pathSeparator)
                                .last,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  _textField(
                    controller: _linkedInController,
                    label: 'LinkedIn Profile',
                    hint: 'Optional',
                    keyboardType: TextInputType.url,
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(context, 'Cover Letter'),

                  const SizedBox(height: 16),

                  _textField(
                    controller: _coverLetterController,
                    label: 'Cover Letter',
                    maxLines: 7,
                    validator: _requiredValidator,
                  ),

                  const SizedBox(height: 32),

                  BlocBuilder<ApplicationsCubit, ApplicationsState>(
                    builder: (context, state) {
                      final isLoading =
                          state is ApplicationsLoading || _isUploadingCv;

                      return SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: isLoading ? null : _submitApplication,
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Submit Application'),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}
