import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/task/task_bloc.dart';
import 'package:oms/view/pages/taskScreen/task_screen.dart';

class TaskScreenWrapper extends StatelessWidget {
  final String projectId;
  final String projectName;

  const TaskScreenWrapper({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TaskBloc>(
      create: (context) =>
          TaskBloc(authBloc: context.read<AuthBloc>())
            ..add(FetchTasksEvent(projectId: projectId)),
      child: TaskScreen(projectId: projectId, projectName: projectName),
    );
  }
}
