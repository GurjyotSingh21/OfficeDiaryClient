import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/emp_leave/emp_leave_bloc.dart';
import 'package:oms/model/leave_model.dart';
import 'package:oms/view/widgets/leave_summary_view.dart';
import 'package:intl/intl.dart';
import 'package:oms/controllers/services/leave_service.dart';

class EmpLeaveScreen extends StatelessWidget {
  const EmpLeaveScreen({super.key});

  String _calculateDays(String from, String to) {
    try {
      final start = DateTime.parse(from);
      final end = DateTime.parse(to);
      return "${end.difference(start).inDays + 1} Days";
    } catch (_) {
      return "";
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat("dd-MMM-yyyy").format(parsed);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatDateMonth(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat("dd MMM").format(parsed);
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final authBloc = context.read<AuthBloc>();
        final authState = authBloc.state;
        final user = authState is Authenticated ? authState.user : null;
        final userId = user?['id']?.toString();
        final email = user?['email'];

        if (userId == null || email == null) {
          throw Exception("Cannot initialize LeaveBloc: missing user info");
        }

        return LeaveBloc(
          authBloc: authBloc,
          leaveService: LeaveService(userId: userId, email: email),
        )..add(FetchLeavesEvent());
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: BlocBuilder<LeaveBloc, LeaveState>(
          builder: (context, state) {
            if (state is LeaveLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is LeaveFailure) {
              return Center(child: Text("Error: ${state.error}"));
            }
            if (state is LeaveLoaded) {
              final leaves = state.leaves;

              // Split leaves by status
              final pending = <LeaveModel>[];
              final approved = <LeaveModel>[];
              final rejected = <LeaveModel>[];

              for (final leave in leaves) {
                final status = leave.status.toLowerCase();
                if (status == "pending") {
                  pending.add(leave);
                } else if (status == "approved") {
                  approved.add(leave);
                } else if (status == "rejected") {
                  rejected.add(leave);
                }
              }

              final totalLeaves = 12;
              final leaveUsed = approved.length;
              final availableLeave = totalLeaves - leaveUsed;

              return LeaveSummaryView(
                pending: pending,
                approved: approved,
                rejected: rejected,
                availableLeave: availableLeave,
                leaveUsed: leaveUsed,
                formatDate: _formatDate,
                formatDateMonth: _formatDateMonth,
                calculateDays: _calculateDays,
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
