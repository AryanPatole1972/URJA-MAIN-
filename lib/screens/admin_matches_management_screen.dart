import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';
import '../utils/app_theme.dart';
import '../models/match_model.dart';
import '../models/team_model.dart';
import '../models/sport_model.dart';

class AdminMatchesManagementScreen extends StatefulWidget {
  const AdminMatchesManagementScreen({Key? key}) : super(key: key);

  @override
  _AdminMatchesManagementScreenState createState() => _AdminMatchesManagementScreenState();
}

class _AdminMatchesManagementScreenState extends State<AdminMatchesManagementScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    await adminProvider.getMatches();
    await adminProvider.getTeams();
    await adminProvider.getSports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Matches Management'),
        backgroundColor: AppColors.backgroundLight,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, child) {
          if (adminProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Header with Add Button
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text(
                      'Matches',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: adminProvider.teams.length < 2
                          ? null
                          : () => _showAddMatchDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Match'),
                    ),
                  ],
                ),
              ),

              // Matches List
              Expanded(
                child: adminProvider.matches.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.event_note,
                              size: 80,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Matches Available',
                              style: TextStyle(
                                fontSize: 20,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              adminProvider.teams.length < 2
                                  ? 'Add at least 2 teams to create matches'
                                  : 'Add matches to start organizing events',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: adminProvider.matches.length,
                          itemBuilder: (context, index) {
                            final match = adminProvider.matches[index];
                            return _buildMatchCard(match);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMatchCard(MatchModel match) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(match.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    match.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  match.sport,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _showEditMatchDialog(match);
                        break;
                      case 'delete':
                        _showDeleteConfirmation(match);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Teams and Score
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        match.team1.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Center(
                          child: Text(
                            match.team1Score?.toString() ?? '0',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'VS',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        match.team2.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Center(
                          child: Text(
                            match.team2Score?.toString() ?? '0',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Match Details
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Start: ${_formatDateTime(match.startTime)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                if (match.venue != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        match.venue!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
                if (match.description != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          match.description!,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'live':
        return AppColors.error;
      case 'scheduled':
        return AppColors.warning;
      case 'finished':
        return AppColors.success;
      case 'cancelled':
        return AppColors.textSecondary;
      default:
        return AppColors.primary;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showAddMatchDialog() {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final venueController = TextEditingController();
    final descriptionController = TextEditingController();
    TeamModel? selectedTeam1;
    TeamModel? selectedTeam2;
    SportModel? selectedSport;
    DateTime selectedDateTime = DateTime.now().add(const Duration(hours: 1));
    String selectedStatus = 'scheduled';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Filter teams by selected sport
          final availableTeams = selectedSport != null
              ? adminProvider.teams.where((team) => 
                  team.sportId == selectedSport!.id || team.sport == selectedSport!.name).toList()
              : adminProvider.teams;

          return AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('Add New Match', style: TextStyle(color: AppColors.textPrimary)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<SportModel>(
                    value: selectedSport,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Sport',
                    ),
                    items: adminProvider.sports.map((sport) {
                      return DropdownMenuItem(
                        value: sport,
                        child: Text(sport.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSport = value;
                        selectedTeam1 = null;
                        selectedTeam2 = null;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<TeamModel>(
                    value: selectedTeam1,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Team 1',
                    ),
                    items: availableTeams.map((team) {
                      return DropdownMenuItem(
                        value: team,
                        child: Text(team.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTeam1 = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<TeamModel>(
                    value: selectedTeam2,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Team 2',
                    ),
                    items: availableTeams.where((team) => team != selectedTeam1).map((team) {
                      return DropdownMenuItem(
                        value: team,
                        child: Text(team.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTeam2 = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: venueController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Venue (Optional)',
                      hintText: 'Enter venue',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      hintText: 'Enter match description',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Match Date & Time', style: TextStyle(color: AppColors.textPrimary)),
                    subtitle: Text(
                      _formatDateTime(selectedDateTime),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    trailing: const Icon(Icons.calendar_today, color: AppColors.primary),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (selectedSport == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a sport')),
                    );
                    return;
                  }

                  if (selectedTeam1 == null || selectedTeam2 == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select both teams')),
                    );
                    return;
                  }

                  Navigator.of(context).pop();

                  final success = await adminProvider.createMatch(
                    selectedSport!.id,
                    selectedTeam1!.id,
                    selectedTeam2!.id,
                    selectedDateTime,
                    venueController.text.trim().isEmpty ? null : venueController.text.trim(),
                    descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
                  );

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Match added successfully')),
                    );
                  }
                },
                child: const Text('Add Match'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditMatchDialog(MatchModel match) {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final venueController = TextEditingController(text: match.venue ?? '');
    final descriptionController = TextEditingController(text: match.description ?? '');
    
    // Find the current sport and teams
    SportModel? selectedSport = adminProvider.sports.firstWhere(
      (sport) => sport.name == match.sport || sport.id == match.sport,
      orElse: () => adminProvider.sports.isNotEmpty ? adminProvider.sports.first : SportModel(id: '', name: '', description: ''),
    );
    
    TeamModel? selectedTeam1 = adminProvider.teams.firstWhere(
      (team) => team.id == match.team1.id,
      orElse: () => match.team1,
    );
    
    TeamModel? selectedTeam2 = adminProvider.teams.firstWhere(
      (team) => team.id == match.team2.id,
      orElse: () => match.team2,
    );
    
    DateTime selectedDateTime = match.startTime;
    String selectedStatus = match.status;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Filter teams by selected sport
          final availableTeams = selectedSport != null
              ? adminProvider.teams.where((team) => 
                  team.sportId == selectedSport!.id || team.sport == selectedSport!.name).toList()
              : adminProvider.teams;

          return AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('Edit Match', style: TextStyle(color: AppColors.textPrimary)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<SportModel>(
                    value: selectedSport,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Sport',
                    ),
                    items: adminProvider.sports.map((sport) {
                      return DropdownMenuItem(
                        value: sport,
                        child: Text(sport.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSport = value;
                        // Reset teams if sport changes
                        final newAvailableTeams = value != null
                            ? adminProvider.teams.where((team) => 
                                team.sportId == value.id || team.sport == value.name).toList()
                            : adminProvider.teams;
                        
                        if (!newAvailableTeams.contains(selectedTeam1)) {
                          selectedTeam1 = null;
                        }
                        if (!newAvailableTeams.contains(selectedTeam2)) {
                          selectedTeam2 = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<TeamModel>(
                    value: selectedTeam1,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Team 1',
                    ),
                    items: availableTeams.map((team) {
                      return DropdownMenuItem(
                        value: team,
                        child: Text(team.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTeam1 = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<TeamModel>(
                    value: selectedTeam2,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Team 2',
                    ),
                    items: availableTeams.where((team) => team != selectedTeam1).map((team) {
                      return DropdownMenuItem(
                        value: team,
                        child: Text(team.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTeam2 = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: venueController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Venue (Optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Status',
                    ),
                    items: ['scheduled', 'live', 'finished', 'cancelled'].map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date & Time',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _formatDateTime(selectedDateTime),
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (selectedSport == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a sport')),
                    );
                    return;
                  }

                  if (selectedTeam1 == null || selectedTeam2 == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select both teams')),
                    );
                    return;
                  }

                  Navigator.of(context).pop();

                  // Create updated MatchModel with sport ID stored in sport field for backend compatibility
                  final updatedMatch = MatchModel(
                    id: match.id,
                    sport: selectedSport!.id, // Store the sport ID in the sport field for backend
                    team1: selectedTeam1!,
                    team2: selectedTeam2!,
                    startTime: selectedDateTime,
                    venue: venueController.text.trim().isEmpty ? null : venueController.text.trim(),
                    description: descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
                    status: selectedStatus,
                    team1Score: match.team1Score,
                    team2Score: match.team2Score,
                    history: match.history,
                  );

                  final success = await adminProvider.updateMatch(updatedMatch);

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Match updated successfully')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to update match')),
                    );
                  }
                },
                child: const Text('Update Match'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(MatchModel match) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Match', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Are you sure you want to delete this match? This action cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();

              final adminProvider = Provider.of<AdminProvider>(context, listen: false);
              final success = await adminProvider.deleteMatch(match.id);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Match deleted successfully')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}