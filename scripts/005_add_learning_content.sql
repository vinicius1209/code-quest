-- Add learning_content field to modules table
alter table public.modules
add column if not exists learning_content jsonb;

-- Add comment to explain the structure
comment on column public.modules.learning_content is 'JSON structure: {
  "theory": "Explanation of the concept",
  "examples": ["Example 1", "Example 2"],
  "tips": ["Tip 1", "Tip 2"],
  "keyPoints": ["Point 1", "Point 2"]
}';
