import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/job_entity.dart';
import '../controller/job_details_cubit.dart';
import '../../../applications/presentation/pages/apply_job_view.dart';

class JobDetailsView extends StatelessWidget {
  final int jobId;

  const JobDetailsView({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => Injection.createJobDetailsCubit()..getJobById(jobId),
      child: const _JobDetailsBody(),
    );
  }
}

class _JobDetailsBody extends StatelessWidget {
  const _JobDetailsBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: BlocBuilder<JobDetailsCubit, JobDetailsState>(
        builder: (context, state) {
          if (state is JobDetailsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is JobDetailsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load job details.\n${state.message}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (state is JobDetailsLoaded) {
            return _JobDetailsContent(job: state.job);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _JobDetailsContent extends StatelessWidget {
  final JobEntity job;

  const _JobDetailsContent({required this.job});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            child: Icon(
              Icons.business_center_outlined,
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            job.title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(job.company, style: Theme.of(context).textTheme.titleMedium),

          const SizedBox(height: 20),

          _JobInfoRow(icon: Icons.location_on_outlined, text: job.location),

          const SizedBox(height: 12),

          _JobInfoRow(icon: Icons.work_outline, text: job.type),

          const SizedBox(height: 12),

          _JobInfoRow(icon: Icons.category_outlined, text: job.category),

          const SizedBox(height: 12),

          _JobInfoRow(
            icon: Icons.workspace_premium_outlined,
            text: job.experience,
          ),

          if (job.salary != null) ...[
            const SizedBox(height: 12),
            _JobInfoRow(
              icon: Icons.payments_outlined,
              text: '${job.salary!.toStringAsFixed(0)} EGP',
            ),
          ],

          const SizedBox(height: 32),

          Text(
            'Job Description',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Text(
            job.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider(
                      create: (_) => Injection.createApplicationsCubit(),
                      child: ApplyJobView(jobId: job.id),
                    ),
                  ),
                );
              },
              child: const Text('Apply Now'),
            ),
          ),
        ],
      ),
    );
  }
}

class _JobInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _JobInfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}
