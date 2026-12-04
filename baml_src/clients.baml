// Learn more about clients at https://docs.boundaryml.com/docs/snippets/clients/overview

// OpenAI's dated GPT-5 snapshots (gpt-5-2025-08-07, gpt-5-mini-2025-08-07)
// shut down on 2026-12-11. gpt-6-luna replaces them; it rejects custom
// temperature, top_p, and max_tokens, so none are set here.
// See https://platform.openai.com/docs/deprecations.

// Using the new OpenAI Responses API for enhanced formatting
client<llm> CustomGPT6Luna {
  provider openai-responses
  retry_policy Exponential
  options {
    model "gpt-6-luna"
    api_key env.OPENAI_API_KEY
  }
}

// Anthropic Claude models. Sonnet 4, Opus 4.1, and Haiku 3.5 were retired;
// calls to their IDs return not_found_error.
client<llm> CustomOpus4 {
  provider anthropic
  options {
    model "claude-opus-4-8"
    api_key env.ANTHROPIC_API_KEY
  }
}

// Thinking is disabled: Sonnet 5 turns adaptive thinking on by default, which
// adds latency and cost without helping literal receipt extraction.
client<llm> CustomSonnet5 {
  provider anthropic
  options {
    model "claude-sonnet-5"
    api_key env.ANTHROPIC_API_KEY
    thinking {
      type "disabled"
    }
  }
}

client<llm> CustomHaiku {
  provider anthropic
  retry_policy Constant
  options {
    model "claude-haiku-4-5"
    api_key env.ANTHROPIC_API_KEY
  }
}

// Example Google AI client (uncomment to use)
// client<llm> CustomGemini {
//   provider google-ai
//   options {
//     model "gemini-2.5-pro"
//     api_key env.GOOGLE_API_KEY
//   }
// }

// Example AWS Bedrock client (uncomment to use)
// client<llm> CustomBedrock {
//   provider aws-bedrock
//   options {
//     model "anthropic.claude-sonnet-4-20250514-v1:0"
//     region "us-east-1"
//     // AWS credentials are auto-detected from env vars
//   }
// }

// Example Azure OpenAI client (uncomment to use)
// client<llm> CustomAzure {
//   provider azure-openai
//   options {
//     model "gpt-5"
//     api_key env.AZURE_OPENAI_API_KEY
//     base_url "https://MY_RESOURCE_NAME.openai.azure.com/openai/deployments/MY_DEPLOYMENT_ID"
//     api_version "2024-10-01-preview"
//   }
// }

// Example Vertex AI client (uncomment to use)
// client<llm> CustomVertex {
//   provider vertex-ai
//   options {
//     model "gemini-2.5-pro"
//     location "us-central1"
//     // Uses Google Cloud Application Default Credentials
//   }
// }

// Example Ollama client for local models (uncomment to use)
// client<llm> CustomOllama {
//   provider openai-generic
//   options {
//     base_url "http://localhost:11434/v1"
//     model "llama4"
//     default_role "user" // Most local models prefer the user role
//     // No API key needed for local Ollama
//   }
// }

// https://docs.boundaryml.com/docs/snippets/clients/round-robin
client<llm> CustomFast {
  provider round-robin
  options {
    // This will alternate between the two clients
    strategy [CustomGPT6Luna, CustomHaiku]
  }
}

// https://docs.boundaryml.com/docs/snippets/clients/retry
retry_policy Constant {
  max_retries 3
  strategy {
    type constant_delay
    delay_ms 200
  }
}

retry_policy Exponential {
  max_retries 2
  strategy {
    type exponential_backoff
    delay_ms 300
    multiplier 1.5
    max_delay_ms 10000
  }
}