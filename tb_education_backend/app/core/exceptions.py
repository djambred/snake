from fastapi import HTTPException, status


class AppException(Exception):
    """Base application exception"""
    def __init__(self, message: str, status_code: int = 500):
        self.message = message
        self.status_code = status_code
        super().__init__(self.message)


class NotFoundException(AppException):
    """Resource not found exception"""
    def __init__(self, message: str = "Resource not found"):
        super().__init__(message, status_code=status.HTTP_404_NOT_FOUND)


class UnauthorizedException(AppException):
    """Unauthorized access exception"""
    def __init__(self, message: str = "Unauthorized"):
        super().__init__(message, status_code=status.HTTP_401_UNAUTHORIZED)


class ForbiddenException(AppException):
    """Forbidden access exception"""
    def __init__(self, message: str = "Forbidden"):
        super().__init__(message, status_code=status.HTTP_403_FORBIDDEN)


class BadRequestException(AppException):
    """Bad request exception"""
    def __init__(self, message: str = "Bad request"):
        super().__init__(message, status_code=status.HTTP_400_BAD_REQUEST)


class ConflictException(AppException):
    """Resource conflict exception"""
    def __init__(self, message: str = "Resource conflict"):
        super().__init__(message, status_code=status.HTTP_409_CONFLICT)


class ValidationException(AppException):
    """Validation error exception"""
    def __init__(self, message: str = "Validation error"):
        super().__init__(message, status_code=status.HTTP_422_UNPROCESSABLE_ENTITY)


class GameException(AppException):
    """Game-related exception"""
    pass


class GameNotFoundError(GameException):
    """Game not found"""
    def __init__(self, game_id: str):
        super().__init__(f"Game with ID {game_id} not found", status.HTTP_404_NOT_FOUND)


class GameFullError(GameException):
    """Game is full"""
    def __init__(self):
        super().__init__("Game is full", status.HTTP_400_BAD_REQUEST)


class GameAlreadyStartedError(GameException):
    """Game already started"""
    def __init__(self):
        super().__init__("Game has already started", status.HTTP_400_BAD_REQUEST)


class NotPlayersTurnError(GameException):
    """Not player's turn"""
    def __init__(self):
        super().__init__("It's not your turn", status.HTTP_400_BAD_REQUEST)


class PlayerNotFoundError(GameException):
    """Player not found"""
    def __init__(self, player_id: str):
        super().__init__(f"Player with ID {player_id} not found", status.HTTP_404_NOT_FOUND)


class QuestionNotFoundException(AppException):
    """Question not found"""
    def __init__(self, question_id: str):
        super().__init__(f"Question with ID {question_id} not found", status.HTTP_404_NOT_FOUND)


class UserNotFoundException(AppException):
    """User not found"""
    def __init__(self, user_id: str):
        super().__init__(f"User with ID {user_id} not found", status.HTTP_404_NOT_FOUND)


class EmailAlreadyExistsError(AppException):
    """Email already exists"""
    def __init__(self):
        super().__init__("Email already registered", status.HTTP_409_CONFLICT)


class UsernameAlreadyExistsError(AppException):
    """Username already exists"""
    def __init__(self):
        super().__init__("Username already taken", status.HTTP_409_CONFLICT)


class InvalidCredentialsError(AppException):
    """Invalid credentials"""
    def __init__(self):
        super().__init__("Invalid credentials", status.HTTP_401_UNAUTHORIZED)


class InactiveUserError(AppException):
    """User is inactive"""
    def __init__(self):
        super().__init__("User account is inactive", status.HTTP_403_FORBIDDEN)


class WebSocketException(AppException):
    """WebSocket-related exception"""
    pass


class ConnectionClosedError(WebSocketException):
    """WebSocket connection closed"""
    def __init__(self):
        super().__init__("WebSocket connection closed", status.HTTP_400_BAD_REQUEST)