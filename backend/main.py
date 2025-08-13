from fastapi import FastAPI, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from typing import List
from model_caller import generate_timeline_from_pdf, generate_timeline_from_topics, generate_topics_from_module
from model_timeline import StudyPlan

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/timeline/from-pdf", response_model=StudyPlan)
async def generate_from_pdf(
    file: UploadFile = File(...),
    module_type: str = Form(...),
    duration_days: int = Form(...),
    study_days: str = Form(...),
    daily_hours: int = Form(...),
    start_date: str = Form(...),
):
    contents = await file.read()
    return generate_timeline_from_pdf(contents, module_type, duration_days, study_days, daily_hours, start_date)

@app.post("/timeline/from-topics", response_model=StudyPlan)
async def generate_from_topics(
    topics: List[str] = Form(...),
    module_type: str = Form(...),
    duration_days: int = Form(...),
    study_days: str = Form(...),
    daily_hours: int = Form(...),
    start_date: str = Form(...),
):
    return generate_timeline_from_topics(topics, module_type, duration_days, study_days, daily_hours, start_date)

@app.post("/timeline/from-course", response_model=StudyPlan)
async def generate_from_course(
    course_name: str = Form(...),
    module_type: str = Form(...),
    duration_days: int = Form(...),
    study_days: str = Form(...),
    daily_hours: int = Form(...),
    start_date: str = Form(...),
):
    return generate_topics_from_module(course_name, module_type, duration_days, study_days, daily_hours, start_date)

