FactoryBot.define do
  factory :task do
    title { "MyString" }
    description { "MyText" }
    status { 1 }
    priority { 1 }
    due_date { "2025-11-06 21:40:45" }
    creator { nil }
    assignee { nil }
    completed_at { "2025-11-06 21:40:45" }
  end
end
