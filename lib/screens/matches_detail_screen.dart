import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/team_model.dart';
import '../models/match_model.dart';
import '../utils/app_theme.dart';

class MatchesDetailScreen extends StatefulWidget {
  final TeamModel team;
  final List<MatchModel> matches;

  const MatchesDetailScreen({
    Key? key,
    required this.team,
    required this.matches,
  }) : super(key: key);

  @override
  _MatchesDetailScreenState createState() => _MatchesDetailScreenState();
}

class _MatchesDetailScreenState extends State<MatchesDetailScreen> {
  String selectedFilter = 'All';
  final List<String> filterOptions = ['All', 'Live', 'Completed', 'Upcoming'];

  @override
  Widget build(BuildContext context) {
    final filteredMatches = _filterMatches();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.team.name} Matches', style: const TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filterOptions.map((filter) {
                        final isSelected = selectedFilter == filter;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                              ),
                            ),
                            child: Text(
                              filter,
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: AppColors.backgroundDark,
      body: filteredMatches.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getFilterIcon(),
                    size: 80,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No $selectedFilter Matches',
                    style: const TextStyle(
                      fontSize: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getEmptyMessage(),
                    style: const TextStyle(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: filteredMatches.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final match = filteredMatches[index];
                return _buildMatchCard(context, match);
              },
            ),
    );
  }

  List<MatchModel> _filterMatches() {
    switch (selectedFilter) {
      case 'Live':
        return widget.matches.where((m) => m.status.toLowerCase() == 'live').toList();
      case 'Completed':
        return widget.matches.where((m) => m.status.toLowerCase() == 'completed').toList();
      case 'Upcoming':
        return widget.matches.where((m) => m.status.toLowerCase() == 'upcoming').toList();
      default:
        return widget.matches;
    }
  }

  IconData _getFilterIcon() {
    switch (selectedFilter) {
      case 'Live':
        return Icons.radio_button_checked;
      case 'Completed':
        return Icons.check_circle;
      case 'Upcoming':
        return Icons.schedule;
      default:
        return Icons.sports_soccer;
    }
  }

  String _getEmptyMessage() {
    switch (selectedFilter) {
      case 'Live':
        return 'No live matches for ${widget.team.name}';
      case 'Completed':
        return 'No completed matches for ${widget.team.name}';
      case 'Upcoming':
        return 'No upcoming matches for ${widget.team.name}';
      default:
        return 'No matches found for ${widget.team.name}';
    }
  }

  Widget _buildMatchCard(BuildContext context, MatchModel match) {
    final isLive = match.status.toLowerCase() == 'live';
    final isCompleted = match.status.toLowerCase() == 'completed';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status indicator
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(match.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLive)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      Text(
                        match.status.toUpperCase(),
                        style: TextStyle(
                          color: _getStatusColor(match.status),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (match.startTime != null)
                  Text(
                    DateFormat('MMM dd, yyyy • HH:mm').format(match.startTime!),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Teams and score
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildTeamInfo(match.team1?.name ?? 'Team 1', true),
                      const SizedBox(height: 8),
                      _buildTeamInfo(match.team2?.name ?? 'Team 2', false),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        match.team1Score?.toString() ?? '-',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isCompleted && (match.team1Score ?? 0) > (match.team2Score ?? 0)
                              ? AppColors.success
                              : AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'VS',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        match.team2Score?.toString() ?? '-',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isCompleted && (match.team2Score ?? 0) > (match.team1Score ?? 0)
                              ? AppColors.success
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (match.venue?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    match.venue!,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],

            if (match.description?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Text(
                match.description!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTeamInfo(String teamName, bool isTeam1) {
    final isCurrentTeam = teamName == widget.team.name;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrentTeam 
            ? AppColors.primary.withOpacity(0.1)
            : AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: isCurrentTeam 
            ? Border.all(color: AppColors.primary.withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCurrentTeam 
                  ? AppColors.primary.withOpacity(0.2)
                  : AppColors.textSecondary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.group,
              size: 16,
              color: isCurrentTeam ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teamName,
              style: TextStyle(
                color: isCurrentTeam ? AppColors.primary : AppColors.textPrimary,
                fontWeight: isCurrentTeam ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'live':
        return AppColors.error;
      case 'completed':
        return AppColors.success;
      case 'upcoming':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }
}