import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/appointment_repository_impl.dart';
import '../../domain/repositories/appointment_repository.dart';

final appointmentRepositoryProvider =
    Provider<AppointmentRepository>((ref) => AppointmentRepositoryImpl());
