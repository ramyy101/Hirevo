import 'package:job_finder_app/workspace.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../job_details/presentation/pages/job_details_view.dart';
import '../../../saved_jobs/presentation/controller/saved_jobs_cubit.dart';
import '../controller/home_state.dart';
import '../../../job_details/presentation/controller/search_cubit.dart';
import '../../../job_details/presentation/controller/search_state.dart';
import '../../../../core/di/injection.dart';
import '../controller/home_cubit.dart';
import '../../../../core/routes/app_router.dart';
import '../../../auth/data/datasource/auth_data_source.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/domain/usecases/logout_usecase.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => Injection.createHomeCubit()..loadJobs()),
        BlocProvider(
          create: (_) => Injection.createSavedJobsCubit()..getSavedJobs(),
        ),
      ],
      child: Scaffold(
        drawer: const _AppDrawer(),

        appBar: AppBar(
          title: const Text('Hirevo'),
          centerTitle: false,
          actions: [
            IconButton(
              onPressed: () => workspace(context),
              icon: const Icon(Icons.work_outline),
            ),
            const SizedBox(width: 8),
          ],
        ),

        body: _buildCurrentPage(),

        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_currentIndex) {
      case 1:
        return const _SearchPage();

      case 2:
        return const _SavedJobsPage();

      case 3:
        return const _ProfilePage();

      default:
        return BlocProvider(
          create: (_) => Injection.createSearchCubit(),
          child: const _HomePage(),
        );
    }
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();
  bool _isJobSaved(BuildContext context, int jobId) {
    final state = context.read<SavedJobsCubit>().state;

    if (state is SavedJobsLoaded) {
      return state.jobs.any((savedJob) => savedJob.jobId == jobId);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Find your next opportunity',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              'Discover jobs that match your skills and career goals.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            const _HomeSearchField(),

            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Job Categories',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(onPressed: () {}, child: const Text('See All')),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: const [
                  _CategoryCard(icon: Icons.code_outlined, title: 'Software'),
                  _CategoryCard(
                    icon: Icons.design_services_outlined,
                    title: 'Design',
                  ),
                  _CategoryCard(
                    icon: Icons.business_center_outlined,
                    title: 'Business',
                  ),
                  _CategoryCard(icon: Icons.analytics_outlined, title: 'Data'),
                ],
              ),
            ),

            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recommended Jobs',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(onPressed: () {}, child: const Text('See All')),
              ],
            ),

            const SizedBox(height: 12),

            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state is HomeLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (state is HomeError) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'Failed to load jobs.\n${state.message}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (state is HomeLoaded) {
                  if (state.jobs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('No jobs available.')),
                    );
                  }

                  return Column(
                    children: state.jobs.map((job) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _JobCard(
                          id: job.id,
                          title: job.title,
                          company: job.company,
                          location: job.location,
                          type: job.type,
                          isSaved: _isJobSaved(context, job.id),
                          onBookmarkPressed: () {
                            final savedCubit = context.read<SavedJobsCubit>();

                            if (_isJobSaved(context, job.id)) {
                              savedCubit.removeSavedJob(job.id);
                            } else {
                              savedCubit.saveJob(job.id);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSearchField extends StatefulWidget {
  const _HomeSearchField();

  @override
  State<_HomeSearchField> createState() => _HomeSearchFieldState();
}

class _HomeSearchFieldState extends State<_HomeSearchField> {
  final TextEditingController _controller = TextEditingController();
  bool _isJobSaved(BuildContext context, int jobId) {
    final state = context.read<SavedJobsCubit>().state;

    if (state is SavedJobsLoaded) {
      return state.jobs.any((savedJob) => savedJob.jobId == jobId);
    }

    return false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final query = _controller.text.trim();

    if (query.isEmpty) {
      return;
    }

    context.read<SearchCubit>().searchJobs(query: query);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
          decoration: InputDecoration(
            hintText: 'Search jobs, companies...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              onPressed: _search,
              icon: const Icon(Icons.search),
            ),
          ),
        ),

        const SizedBox(height: 16),

        BlocBuilder<SearchCubit, SearchState>(
          builder: (context, state) {
            if (state is SearchLoading) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              );
            }

            if (state is SearchError) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Failed to search jobs.\n${state.message}',
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (state is SearchLoaded) {
              if (state.jobs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('No jobs found.'),
                );
              }

              return Column(
                children: state.jobs.map((job) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _JobCard(
                      id: job.id,
                      title: job.title,
                      company: job.company,
                      location: job.location,
                      type: job.type,
                      isSaved: _isJobSaved(context, job.id),
                      onBookmarkPressed: () {
                        final savedCubit = context.read<SavedJobsCubit>();

                        if (_isJobSaved(context, job.id)) {
                          savedCubit.removeSavedJob(job.id);
                        } else {
                          savedCubit.saveJob(job.id);
                        }
                      },
                    ),
                  );
                }).toList(),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}

class _SearchPage extends StatelessWidget {
  const _SearchPage();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => Injection.createSearchCubit(),
      child: const _SearchPageBody(),
    );
  }
}

class _SearchPageBody extends StatefulWidget {
  const _SearchPageBody();

  @override
  State<_SearchPageBody> createState() => _SearchPageBodyState();
}

class _SearchPageBodyState extends State<_SearchPageBody> {
  final TextEditingController _searchController = TextEditingController();

  String? _selectedLocation;
  String? _selectedType;
  String? _selectedCategory;
  String? _selectedExperience;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    final query = _searchController.text.trim();

    context.read<SearchCubit>().searchJobs(
      query: query.isEmpty ? null : query,
      location: _selectedLocation,
      type: _selectedType,
      category: _selectedCategory,
      experience: _selectedExperience,
    );
  }

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        String? location = _selectedLocation;
        String? type = _selectedType;
        String? category = _selectedCategory;
        String? experience = _selectedExperience;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filters',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    DropdownButtonFormField<String>(
                      value: location,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Cairo', child: Text('Cairo')),
                        DropdownMenuItem(value: 'Giza', child: Text('Giza')),
                        DropdownMenuItem(
                          value: 'Alexandria',
                          child: Text('Alexandria'),
                        ),
                        DropdownMenuItem(
                          value: 'Remote',
                          child: Text('Remote'),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() {
                          location = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: type,
                      decoration: const InputDecoration(
                        labelText: 'Job Type',
                        prefixIcon: Icon(Icons.work_outline),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Full Time',
                          child: Text('Full Time'),
                        ),
                        DropdownMenuItem(
                          value: 'Part Time',
                          child: Text('Part Time'),
                        ),
                        DropdownMenuItem(
                          value: 'Hybrid',
                          child: Text('Hybrid'),
                        ),
                        DropdownMenuItem(
                          value: 'Internship',
                          child: Text('Internship'),
                        ),
                        DropdownMenuItem(
                          value: 'Freelance',
                          child: Text('Freelance'),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() {
                          type = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Software',
                          child: Text('Software'),
                        ),
                        DropdownMenuItem(
                          value: 'Design',
                          child: Text('Design'),
                        ),
                        DropdownMenuItem(
                          value: 'Business',
                          child: Text('Business'),
                        ),
                        DropdownMenuItem(value: 'Data', child: Text('Data')),
                      ],
                      onChanged: (value) {
                        setModalState(() {
                          category = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: experience,
                      decoration: const InputDecoration(
                        labelText: 'Experience',
                        prefixIcon: Icon(Icons.timeline_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Entry Level',
                          child: Text('Entry Level'),
                        ),
                        DropdownMenuItem(
                          value: 'Junior',
                          child: Text('Junior'),
                        ),
                        DropdownMenuItem(
                          value: 'Mid Level',
                          child: Text('Mid Level'),
                        ),
                        DropdownMenuItem(
                          value: 'Senior',
                          child: Text('Senior'),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() {
                          experience = value;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                location = null;
                                type = null;
                                category = null;
                                experience = null;
                              });
                            },
                            child: const Text('Clear'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              setState(() {
                                _selectedLocation = location;
                                _selectedType = type;
                                _selectedCategory = category;
                                _selectedExperience = experience;
                              });

                              Navigator.pop(context);
                              _search();
                            },
                            child: const Text('Apply Filters'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  bool _isJobSaved(BuildContext context, int jobId) {
    final state = context.read<SavedJobsCubit>().state;

    if (state is SavedJobsLoaded) {
      return state.jobs.any((savedJob) => savedJob.jobId == jobId);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search Jobs',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search for jobs...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _openFilters,
                  icon: const Icon(Icons.tune_outlined),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) {
                  if (state is SearchInitial) {
                    return const Center(
                      child: Text('Search for jobs to see results.'),
                    );
                  }

                  if (state is SearchLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is SearchError) {
                    return Center(
                      child: Text(
                        'Failed to search jobs.\n'
                        '${state.message}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (state is SearchLoaded) {
                    if (state.jobs.isEmpty) {
                      return const Center(child: Text('No jobs found.'));
                    }

                    return ListView.builder(
                      itemCount: state.jobs.length,
                      itemBuilder: (context, index) {
                        final job = state.jobs[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _JobCard(
                            id: job.id,
                            title: job.title,
                            company: job.company,
                            location: job.location,
                            type: job.type,
                            isSaved: _isJobSaved(context, job.id),
                            onBookmarkPressed: () {
                              final savedCubit = context.read<SavedJobsCubit>();

                              if (_isJobSaved(context, job.id)) {
                                savedCubit.removeSavedJob(job.id);
                              } else {
                                savedCubit.saveJob(job.id);
                              }
                            },
                          ),
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedJobsPage extends StatelessWidget {
  const _SavedJobsPage();

  @override
  Widget build(BuildContext context) {
    return const _SavedJobsPageBody();
  }
}

class _SavedJobsPageBody extends StatelessWidget {
  const _SavedJobsPageBody();
  bool _isJobSaved(BuildContext context, int jobId) {
    final state = context.read<SavedJobsCubit>().state;

    if (state is SavedJobsLoaded) {
      return state.jobs.any((savedJob) => savedJob.jobId == jobId);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saved Jobs',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: BlocBuilder<SavedJobsCubit, SavedJobsState>(
                builder: (context, state) {
                  if (state is SavedJobsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is SavedJobsError) {
                    return Center(
                      child: Text(
                        'Failed to load saved jobs.\n'
                        '${state.message}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (state is SavedJobsLoaded) {
                    final jobs = state.jobs
                        .where((savedJob) => savedJob.job != null)
                        .toList();

                    if (jobs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bookmark_border,
                              size: 72,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'No Saved Jobs',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Jobs you save will appear here.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: jobs.length,
                      itemBuilder: (context, index) {
                        final savedJob = jobs[index];
                        final job = savedJob.job!;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _JobCard(
                            id: job.id,
                            title: job.title,
                            company: job.company,
                            location: job.location,
                            type: job.type,
                            isSaved: _isJobSaved(context, job.id),
                            onBookmarkPressed: () {
                              final savedCubit = context.read<SavedJobsCubit>();

                              if (_isJobSaved(context, job.id)) {
                                savedCubit.removeSavedJob(job.id);
                              } else {
                                savedCubit.saveJob(job.id);
                              }
                            },
                          ),
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 48,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.person_outline,
                size: 50,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'My Profile',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              'Manage your profile and career information.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),

            const SizedBox(height: 32),

            _ProfileOption(
              icon: Icons.person_outline,
              title: 'Account',
              onTap: () => workspace(context, 'Account'),
            ),

            _ProfileOption(
              icon: Icons.work_outline,
              title: 'My Applications',
              onTap: () => workspace(context, 'Applications'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const _CategoryCard({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),

          const SizedBox(height: 8),

          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final int id;
  final String title;
  final String company;
  final String location;
  final String type;
  final bool isSaved;
  final VoidCallback? onBookmarkPressed;

  const _JobCard({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    this.isSaved = false,
    this.onBookmarkPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => JobDetailsView(jobId: id)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
                child: Icon(
                  Icons.business_center_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      company,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),

                        const SizedBox(width: 4),

                        Expanded(
                          child: Text(
                            location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Theme.of(context).colorScheme.secondaryContainer,
                      ),
                      child: Text(
                        type,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: onBookmarkPressed,
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border_outlined,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.work_outline,
                      size: 30,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hirevo',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Find your next opportunity',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () => workspace(context, 'Settings'),
            ),

            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              onTap: () => workspace(context, 'Help & Support'),
            ),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Hirevo'),
              onTap: () => workspace(context, 'About Hirevo'),
            ),

            const Spacer(),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                final logoutUseCase = LogoutUseCase(
                  AuthRepositoryImpl(AuthDataSource()),
                );

                await logoutUseCase();

                if (context.mounted) {
                  context.go(AppRouter.login);
                }
              },
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
