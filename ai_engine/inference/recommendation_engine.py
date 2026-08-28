class RecommendationEngine:
    def __init__(self, profile_engine):
        self.profile = profile_engine

    def get_daily_recommendation(self):
        weak_subjects = self.profile.get_weak_subjects()
        username = self.profile.get_username()
        
        if weak_subjects:
            subj_str = ", ".join(weak_subjects)
            return (f"Hi {username}! Based on your recent test scores, you seem to be struggling with {subj_str}. "
                    f"I strongly recommend scheduling a 1-hour focus session on this today.")
        else:
            return (f"Hi {username}! You're doing great. I recommend maintaining your study streak by tackling "
                    f"your core subjects today or taking a mock exam to measure your progress.")
