import random
from typing import Optional, Dict


class GameAlgorithm:
    """Game logic and algorithms"""
    
    # Board configuration
    BOARD_SIZE = 100
    MIN_DICE_VALUE = 1
    MAX_DICE_VALUE = 6
    
    # Snakes
    SNAKES = {
        98: 78, 95: 75, 92: 88, 87: 24, 83: 42,
        73: 53, 69: 33, 64: 60, 62: 19, 54: 34,
        51: 6, 49: 11, 47: 26, 37: 3, 17: 7
    }
    
    # Ladders
    LADDERS = {
        1: 38, 4: 14, 9: 31, 21: 42, 28: 84,
        36: 44, 51: 67, 71: 91, 80: 100
    }
    
    # Special cells
    INFECTION_CELLS = [12, 25, 38, 52, 67, 81, 94]
    TREATMENT_CELLS = [8, 22, 35, 48, 63, 77, 89]
    PREVENTION_CELLS = [5, 18, 32, 45, 58, 72, 85]
    
    # Health changes
    HEALTH_LOSS_WRONG_ANSWER = {
        'easy': 10,
        'medium': 13,
        'hard': 15
    }
    
    HEALTH_GAIN_CORRECT_ANSWER = {
        'easy': 5,
        'medium': 7,
        'hard': 10
    }
    
    HEALTH_LOSS_SNAKE = 15
    HEALTH_GAIN_LADDER = 10
    
    # Points
    POINTS_CORRECT_ANSWER = {
        'easy': 10,
        'medium': 15,
        'hard': 20
    }
    
    POINTS_WRONG_ANSWER = -5
    POINTS_LADDER = 15
    POINTS_SNAKE = -10
    POINTS_GAME_WIN = 100
    
    def roll_dice(self) -> int:
        """Roll a dice"""
        return random.randint(self.MIN_DICE_VALUE, self.MAX_DICE_VALUE)
    
    def calculate_new_position(self, current_position: int, dice_value: int) -> int:
        """Calculate new position after dice roll"""
        new_position = current_position + dice_value
        
        # Cannot go beyond winning position
        if new_position > self.BOARD_SIZE:
            return current_position
        
        return new_position
    
    def has_snake(self, position: int) -> bool:
        """Check if position has a snake"""
        return position in self.SNAKES
    
    def has_ladder(self, position: int) -> bool:
        """Check if position has a ladder"""
        return position in self.LADDERS
    
    def get_snake_end(self, position: int) -> Optional[int]:
        """Get snake end position"""
        return self.SNAKES.get(position)
    
    def get_ladder_end(self, position: int) -> Optional[int]:
        """Get ladder end position"""
        return self.LADDERS.get(position)
    
    def apply_snake_or_ladder(self, position: int) -> int:
        """Apply snake or ladder effect"""
        if self.has_snake(position):
            return self.get_snake_end(position)
        elif self.has_ladder(position):
            return self.get_ladder_end(position)
        return position
    
    def is_special_cell(self, position: int) -> bool:
        """Check if position is a special cell"""
        return (position in self.INFECTION_CELLS or 
                position in self.TREATMENT_CELLS or 
                position in self.PREVENTION_CELLS)
    
    def get_special_cell_type(self, position: int) -> Optional[str]:
        """Get special cell type"""
        if position in self.INFECTION_CELLS:
            return 'infection'
        elif position in self.TREATMENT_CELLS:
            return 'treatment'
        elif position in self.PREVENTION_CELLS:
            return 'prevention'
        return None
    
    def has_won(self, position: int) -> bool:
        """Check if player has won"""
        return position >= self.BOARD_SIZE
    
    def calculate_health_change(
        self,
        is_correct: bool,
        difficulty: str
    ) -> int:
        """Calculate health change based on answer"""
        if is_correct:
            return self.HEALTH_GAIN_CORRECT_ANSWER.get(difficulty, 5)
        else:
            return -self.HEALTH_LOSS_WRONG_ANSWER.get(difficulty, 10)
    
    def calculate_points(
        self,
        is_correct: bool,
        difficulty: str,
        time_taken: int,
        time_limit: int
    ) -> int:
        """Calculate points earned"""
        if not is_correct:
            return self.POINTS_WRONG_ANSWER
        
        base_points = self.POINTS_CORRECT_ANSWER.get(difficulty, 10)
        
        # Time bonus (faster answers get more points)
        time_bonus = 1.0
        if time_taken <= time_limit / 3:
            time_bonus = 1.5
        elif time_taken <= time_limit / 2:
            time_bonus = 1.25
        
        return int(base_points * time_bonus)
    
    def calculate_xp(
        self,
        score: int,
        won: bool,
        difficulty: str
    ) -> int:
        """Calculate experience points"""
        xp = score
        
        if won:
            xp += self.POINTS_GAME_WIN
        
        # Difficulty multiplier
        difficulty_multiplier = {
            'easy': 1.0,
            'medium': 1.25,
            'hard': 1.5
        }
        
        xp = int(xp * difficulty_multiplier.get(difficulty, 1.0))
        
        return xp
    
    def calculate_level(self, xp: int) -> int:
        """Calculate level from XP"""
        # Simple formula: level = sqrt(xp / 100) + 1
        import math
        return int(math.sqrt(xp / 100)) + 1
    
    def calculate_xp_for_next_level(self, current_level: int) -> int:
        """Calculate XP needed for next level"""
        return (current_level ** 2) * 100
    
    def get_ai_move_delay(self, difficulty: str) -> float:
        """Get AI move delay in seconds"""
        delays = {
            'easy': 2.0,
            'medium': 1.5,
            'hard': 1.0
        }
        return delays.get(difficulty, 1.5)
    
    def should_ai_answer_correctly(self, difficulty: str) -> bool:
        """Determine if AI should answer correctly"""
        probabilities = {
            'easy': 0.5,   # 50% chance
            'medium': 0.7, # 70% chance
            'hard': 0.9    # 90% chance
        }
        probability = probabilities.get(difficulty, 0.7)
        return random.random() < probability
    
    def get_random_wrong_option(
        self,
        correct_index: int,
        total_options: int
    ) -> int:
        """Get random wrong option index"""
        options = list(range(total_options))
        options.remove(correct_index)
        return random.choice(options)
    
    def generate_game_summary(
        self,
        final_score: int,
        correct_answers: int,
        wrong_answers: int,
        ladders_climbed: int,
        snakes_bitten: int,
        game_duration: int,
        won: bool
    ) -> Dict:
        """Generate game summary"""
        total_questions = correct_answers + wrong_answers
        accuracy_rate = (correct_answers / total_questions * 100) if total_questions > 0 else 0
        
        return {
            'final_score': final_score,
            'correct_answers': correct_answers,
            'wrong_answers': wrong_answers,
            'accuracy_rate': round(accuracy_rate, 2),
            'ladders_climbed': ladders_climbed,
            'snakes_bitten': snakes_bitten,
            'game_duration': game_duration,
            'won': won
        }