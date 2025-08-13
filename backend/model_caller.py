from datetime import date
import google.generativeai as genai
import json
import re
import os
from dotenv import load_dotenv
from model_timeline import StudyPlan, StudyItem
from pdf_parser import extract_topics_from_pdf

load_dotenv()

genai.configure(api_key=os.getenv("GEMINI_API_KEY"))
model = genai.GenerativeModel("gemini-2.5-pro")
string = (
    f"Break down the timeline so that harder topics take more time and easier topics take less. "
    f"Each item should include:\n"
    f"- startDate (YYYY-MM-DD)\n"
    f"- endDate (YYYY-MM-DD)\n"
    f"- topic\n"
    f"- summary (100-120 words)\n"
    f"- checklist: (a JSON array of specific checklist items for that topic, like [\"Revise formulas\", \"Watch tutorial video\"] — make sure it's an actual JSON array, not a string,even if its a one item it should be a JSON array)\n"
    f"- days: (a JSON array of strings representing the days this topic spans, like [\"Monday\", \"Wednesday\"] - make sure it's an actual JSON array, not a string,even if its a one item it should be a JSON array)\n"
    f"- hours (total time in hours which is needed for that topic to complete)\n"
    f"Respond ONLY and only in this JSON format:\n"
    f"Respond ONLY with a JSON array like: [{{\"startDate\":\"YYYY-MM-DD\",\"endDate\":\"YYYY-MM-DD\",\"topic\":\"...\",\"checklist\":\"...\",\"summary\":\"...\",\"days\":\"...\",\"hours\":\"...\"}}, ...]"
)
def call_gemini(prompt: str):
    response = model.generate_content(prompt)
    response_text = response.text
    try:
        timeline = json.loads(response_text)
    except Exception as e:
        match = re.search(r"\[\s*{.*}\s*\]", response_text, re.DOTALL)
        if match:
            timeline = json.loads(match.group(0))
        else:
            raise ValueError("Failed to parse Gemini JSON: " + str(e))
    return timeline

def format_prompt(topics, duration_days, study_days, daily_hours, start_date, extra_desc=""):
    topic_str = "\n".join(topics)
    prompt = (
        f"You are a helpful study planner. Here are the topics:\n{topic_str}\n"
        f"Distribute them starting from {start_date} over {duration_days} days using {study_days} with {daily_hours} hours per day."
        f" {extra_desc} {string}\n"
    )
    return prompt

def generate_timeline_from_pdf(pdf_bytes, module_type, duration_days, study_days, daily_hours, start_date):
    topics = extract_topics_from_pdf(pdf_bytes)
    prompt = format_prompt(topics, duration_days, study_days, daily_hours, start_date, f"This module is for {module_type}.")
    data = call_gemini(prompt)
    return StudyPlan(timeline=[StudyItem(**item) for item in data])

def generate_timeline_from_topics(topics, module_type, duration_days, study_days, daily_hours, start_date):
    prompt = (
        f"User provided high-level topics: {', '.join(topics)}."
        f" Break these into more fine-grained subtopics for {module_type}. Then distribute them starting from {start_date} across {duration_days} days "
        f"on {study_days} with {daily_hours} hours per day. {string}\n"
    )
    data = call_gemini(prompt)
    return StudyPlan(timeline=[StudyItem(**item) for item in data])

def generate_topics_from_module(course_name, module_type, duration_days, study_days, daily_hours, start_date):
    prompt = (
        f"User wants to study {course_name} as a {module_type} module. Generate suitable topics first, "
        f"then distribute across {duration_days} days on {study_days} with {daily_hours} hours/day starting from {start_date}."
        f"{string}\n"
    )
    data = call_gemini(prompt)
    return StudyPlan(timeline=[StudyItem(**item) for item in data])
