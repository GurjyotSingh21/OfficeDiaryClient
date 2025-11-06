import 'package:flutter/material.dart';
import 'package:oms/controllers/services/team_service.dart';
import 'package:oms/model/team_list_model.dart';

class TeamDropdown extends StatefulWidget {
  final void Function(TeamListModel?) onChanged;
  final TeamListModel? initialValue;

  const TeamDropdown({super.key, required this.onChanged, this.initialValue});

  @override
  _TeamDropdownState createState() => _TeamDropdownState();
}

class _TeamDropdownState extends State<TeamDropdown> {
  final TeamService _teamService = TeamService();
  List<TeamListModel> _teams = [];
  TeamListModel? _selectedTeam;

  @override
  void initState() {
    super.initState();
    _selectedTeam = widget.initialValue;
    _loadTeams();
  }

  Future<void> _loadTeams() async {
    try {
      final teams = await _teamService.fetchTeams();
      if (mounted) {
        setState(() => _teams = teams);
      }
    } catch (e) {
      print('Error loading teams: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TeamListModel>(
      decoration: const InputDecoration(
        labelText: "Assign to Team",
        border: OutlineInputBorder(),
      ),
      value: _selectedTeam,
      items: _teams
          .map(
            (team) => DropdownMenuItem<TeamListModel>(
              value: team,
              child: Text(team.teamName),
            ),
          )
          .toList(),
      onChanged: (team) {
        setState(() => _selectedTeam = team);
        widget.onChanged(team);
      },

      validator: (value) => value == null ? "Please select a team" : null,
    );
  }
}
