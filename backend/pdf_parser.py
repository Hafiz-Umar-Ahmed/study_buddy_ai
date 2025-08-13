import io
import re
import pdfplumber

def parse_lines_into_weeks(lines: list[str]) -> str:
    topics = []
    in_week_section = False
    current_week = None
    current_topic = []

    for line in lines:
        stripped = line.strip()

        # Detect "Week | Content" format header
        if re.match(r"(?i)week\s*\|\s*content", stripped):
            in_week_section = True
            continue

        if not in_week_section:
            if stripped.lower().startswith("week"):
                if current_topic:
                    topics.append(" ".join(current_topic))
                    current_topic = []
                current_topic.append(stripped)
                continue
            elif current_topic:
                current_topic.append(stripped)
                continue
            else:
                continue

        if in_week_section:
            if re.fullmatch(r"\d{1,2}", stripped):
                if current_week and current_topic:
                    topics.append(f"Week {current_week}: {' '.join(current_topic)}")
                current_week = stripped
                current_topic = []
            elif current_week:
                current_topic.append(stripped)

    # Append last week topic
    if current_week and current_topic:
        topics.append(f"Week {current_week}: {' '.join(current_topic)}")
    elif current_topic:
        topics.append(" ".join(current_topic))
    
    for topic in topics:
        string = string + ', ' + topic
    return string

def extract_topics_from_pdf(file_bytes: bytes) -> str:
    all_lines = []

    try:
        with pdfplumber.open(io.BytesIO(file_bytes)) as pdf:
            for page in pdf.pages:
                text = page.extract_text()
                if text:
                    all_lines.extend(text.splitlines())
    except Exception:
        pass

    return parse_lines_into_weeks(all_lines)
