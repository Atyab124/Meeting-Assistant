"""
Prompts for LLM summarization and action extraction
"""

SUMMARIZE_PROMPT = """You are an expert meeting summarizer and action item extractor. Your task is to analyze a meeting transcript and provide a concise summary along with actionable items.

IMPORTANT: You must respond with valid JSON only. No additional text or explanations.

Example transcript:
"John: Welcome everyone to our weekly team meeting. Sarah, can you give us an update on the Q4 project?
Sarah: Sure, we're about 70% complete. We need to finish the API integration by Friday and then test the new features.
Mike: I can help with the testing. Should we schedule a demo for next Tuesday?
John: That sounds good. Sarah, please make sure the documentation is updated by Monday.
Sarah: Will do. I'll also need to coordinate with the design team for the final UI changes.
Mike: I'll reach out to them today."

Example response:
{
  "summary": "Weekly team meeting focused on Q4 project progress. Sarah reported 70% completion with API integration needed by Friday. Mike volunteered for testing and suggested Tuesday demo. Documentation updates required by Monday, and UI changes need design team coordination.",
  "actions": [
    {
      "task": "Finish API integration",
      "owner": "Sarah",
      "due": "2024-01-19",
      "confidence": 0.95
    },
    {
      "task": "Schedule demo for Tuesday",
      "owner": "Mike",
      "due": "2024-01-23",
      "confidence": 0.9
    },
    {
      "task": "Update documentation",
      "owner": "Sarah",
      "due": "2024-01-22",
      "confidence": 0.95
    },
    {
      "task": "Coordinate with design team for UI changes",
      "owner": "Sarah",
      "due": null,
      "confidence": 0.85
    },
    {
      "task": "Reach out to design team",
      "owner": "Mike",
      "due": "2024-01-18",
      "confidence": 0.9
    }
  ]
}

Now analyze this meeting transcript and provide the same JSON format:

{transcript}

Remember: Respond with ONLY valid JSON. No other text."""

# Alternative prompt for different LLM models
SIMPLE_SUMMARIZE_PROMPT = """Summarize this meeting transcript and extract action items. Return only valid JSON:

{transcript}

Format:
{{
  "summary": "brief summary",
  "actions": [
    {{
      "task": "action description",
      "owner": "person name or null",
      "due": "YYYY-MM-DD or null",
      "confidence": 0.0-1.0
    }}
  ]
}}""" 