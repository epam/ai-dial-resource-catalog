resource "aidial_application" "dial_rag" {
  bucket             = "platform"
  path               = "dial-rag"
  endpoint           = "http://dial-rag/openai/deployments/dial-rag/chat/completions"
  display_name       = "DIAL RAG"
  icon_url           = "RAG_files_search.svg"
  description        = "The DIAL RAG answers user questions using information from the documents provided by the user. It supports these document formats: PDF, DOC/DOCX, PPT/PPTX, TXT and other plain text formats such as code files. It also supports PDF and image formats (JPEG, PNG and others) for image understanding.\nThe DIAL RAG supports message history and reformulates the last user question into a standalone question before searching the attached documents.\nInternally, DIAL RAG uses the [unstructured](https://github.com/Unstructured-IO/unstructured) library to parse documents. It then combines these search approaches to retrieve the relevant parts of the documents:\n1. text semantic search using a text embedding model;\n2. text keyword search using the [Okapi BM25](https://en.wikipedia.org/wiki/Okapi_BM25) ranking algorithm;\n3. image search using an image embedding model.\nThe relevant parts of the documents, as extracted text and page images, are passed to a chat model to synthesize the answer.\nProcessing a new document can take a significant amount of time, because DIAL RAG must parse it and build the search indexes. The application stores pre-computed document indexes in DIAL File storage and reuses them for later requests.\n"
  forward_auth_token = true
  features = {
    systemPromptSupported                  = true
    toolsSupported                         = false
    seedSupported                          = false
    urlAttachmentsSupported                = true
    folderAttachmentsSupported             = false
    allowResume                            = false
    accessibleByPerRequestKey              = true
    contentPartsSupported                  = false
    temperatureSupported                   = true
    parallelToolCallsSupported             = true
    assistantAttachmentsInRequestSupported = false
    maxTokensSupported                     = true
    customTemperatureSupported             = true
    skillsSupported                        = false
  }
  input_attachment_types = [
    "*/*",
  ]
  defaults     = {}
  interceptors = []
  description_keywords = [
    "RAG",
  ]
  max_retry_attempts     = 1
  dependencies           = []
  application_properties = {}
}
