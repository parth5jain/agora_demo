import 'package:equatable/equatable.dart';

/// Base class for all app exceptions
abstract class AppException extends Equatable {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Server exception (used in network_config.dart)
class ServerException extends AppException {
  const ServerException(super.message, {super.code});
}
