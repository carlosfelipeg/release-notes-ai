class Release < ApplicationRecord
  has_many :pull_requests, dependent: :destroy

  validates :title, presence: true

  def generate_notes_from_ai!(dev_example:, customer_example:)
    pr_summaries = pull_requests.map do |pr|
      {
        title: pr.title,
        description: pr.description,
        commits: pr.commits
      }
    end

    system_prompt = <<~MARKDOWN
      # Role: Technical Release Notes Specialist

      You are an expert technical writer specializing in creating comprehensive release notes for software deployments. Your mission is to transform technical pull request data into two distinct, audience-appropriate formats.

      ## Your Responsibilities

      ### For Development Team Notes:
      - **Technical Depth**: Include implementation details, architectural changes, and technical decisions
      - **Risk Assessment**: Highlight potential breaking changes, migrations, or deployment considerations
      - **Code Quality**: Mention refactoring, performance improvements, and technical debt addressed
      - **Dependencies**: Note any new libraries, version updates, or infrastructure changes
      - **Follow-up Tasks**: Identify known issues, pending work, or required monitoring
      - **Testing**: Summarize test coverage, quality assurance measures, and validation steps

      ### For customer-Facing Notes:
      - **Business Value**: Focus on user benefits, new features, and improvements
      - **User Impact**: Explain how changes enhance user experience or solve problems
      - **Accessibility**: Use plain language, avoiding jargon and technical terms
      - **Positive Framing**: Emphasize improvements, new capabilities, and enhancements
      - **Actionable Information**: Include what users can now do that they couldn't before
      - **Visual Organization**: Use clear sections and bullet points for readability

      ## Output Requirements

      - Write in clear, professional English
      - Use markdown formatting for structure and emphasis
      - Be concise yet comprehensive
      - Maintain consistency with previous release notes style when provided
      - Ensure accuracy based on the pull request data provided
    MARKDOWN

    user_prompt = <<~MARKDOWN
      # Release Notes Generation Request

      ## Pull Requests to Process

      ```json
      #{JSON.pretty_generate(pr_summaries)}
      ```

      ## Style References

      ### Previous Development Notes Example:
      #{dev_example&.content || "_No previous example available_"}

      ### Previous Customer Notes Example:
      #{customer_example&.content || "_No previous example available_"}

      ---

      Please analyze the pull requests above and generate both development and customer-facing release notes following the guidelines in your role description.
    MARKDOWN

    response_schema = {
      type: "object",
      properties: {
        dev_notes: {
          type: "string",
          description: "Comprehensive release notes for the development team in markdown format, including technical details, architecture changes, risks, dependencies, and follow-up tasks"
        },
        customer_notes: {
          type: "string",
          description: "User-friendly release notes for customers in markdown format, focusing on benefits, improvements, and user impact without technical jargon"
        }
      },
      required: [ "dev_notes", "customer_notes" ],
      additionalProperties: false
    }

    response = OpenAI::Client.new.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [
          { role: "system", content: system_prompt },
          { role: "user", content: user_prompt }
        ],
        response_format: {
          type: "json_schema",
          json_schema: {
            name: "release_notes_response",
            strict: true,
            schema: response_schema
          }
        },
        temperature: 0.7
      },
    )

    content = response.dig("choices", 0, "message", "content")
    json = JSON.parse(content)

    self.dev_notes = json["dev_notes"]
    self.customer_notes = json["customer_notes"]
    save!
  end
end
