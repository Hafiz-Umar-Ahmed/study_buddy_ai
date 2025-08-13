from pydantic import BaseModel
from typing import List

class StudyItem(BaseModel):
    startDate: str
    endDate: str
    topic: str
    summary: str
    checklist: List[str]
    days: List[str] 
    hours: float

class StudyPlan(BaseModel):
    timeline: List[StudyItem]
