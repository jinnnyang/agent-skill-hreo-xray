---
name: hero-xray
description: Interactively builds valid Xray server (server.json) and client (client.json) configuration files, and can generate one from the other. Leverages extensive built-in documentation and examples.
---

# When to use

Use this skill when the user wants to create configuration files for Xray-core. This skill acts as an interactive wizard for the following scenarios:
- Create a new server configuration (`server.json`).
- Create a new client configuration (`client.json`).
- Generate a `client.json` from an existing `server.json`.
- Generate a `server.json` from an existing `client.json`.
- Understand how to configure a specific Xray feature by consulting the built-in documentation and examples.

# When NOT to use

- If the user wants to debug a complex, non-standard configuration issue not covered by the documentation.
- If the user wants to install or manage the Xray service itself (e.g., start, stop, restart).

# Reference Materials

This skill includes comprehensive reference materials located in the `references/` directory. Use them on-demand to answer user questions or find configuration patterns.

*   **Full Documentation (`references/document/` and `references/config/`):** This contains the complete Xray-core documentation. If the user asks about a specific feature (e.g., "how do fallbacks work?"), search for the relevant markdown file in this directory and read it. For example, information on fallbacks can be found in [`references/document/level-1/fallbacks-lv1.md`](references/document/level-1/fallbacks-lv1.md).
*   **Configuration Examples (`references/examples/`):** This directory contains numerous ready-to-use server and client configuration examples for various protocols and transport mechanisms. When starting from scratch, you can list the contents of this directory to help the user choose a base template.

**Use these references proactively:** If the user seems unsure about a term or a choice, offer to look up the relevant documentation or find a similar example.

# Prerequisites

This skill requires the `xray` executable to be in the system's PATH to verify the generated configuration.

# Workflow

The goal is to generate a valid and matching pair of Xray configuration files, using the provided documentation and examples as a guide.

## 1. Determine Action

First, ask the user what they want to do.

> **Question:** "您好！我将引导您创建 Xray 配置文件。我还可以查阅内置的完整文档和配置示例来帮助您。请选择您要执行的操作："
>
> **Suggested Answers:**
> 1. "创建一个新的服务器配置 (server.json)"
> 2. "创建一个新的客户端配置 (client.json)"
> 3. "从一个服务器配置文件 (server.json) 生成客户端配置"
> 4. "从一个客户端配置文件 (client.json) 生成服务器配置"
> 5. "查找一个配置示例 (例如 VLESS+TCP+REALITY)"
> 6. "查询某个功能的文档 (例如 'fallbacks' 的用法)"

## 2. Execute Action

Based on the user's choice, follow the corresponding workflow branch.

### Branch A/B: Create New Configuration (Server or Client)

This branch is for creating a config from scratch.

1.  **Find a Base Example (Optional):** Ask the user if they want to start from a common example.
    > **Action:** List the subdirectories in `references/examples/`.
    > **Question:** "这里有一些常见的配置示例，您想从哪个开始？"
    > If the user chooses an example, read the corresponding `config_server.jsonc` or `config_client.jsonc` as a starting point.
2.  **Interactive Parameter Gathering:** Ask the user for necessary parameters (Protocol, Port, UUID, etc.).
    > **Guidance:** If the user is unsure about any parameter (e.g., "what is 'flow'?"), **do not guess**. Instead, search for the term in the `references/config/` or `references/document/` directories and explain it based on the official documentation. For instance, for "flow", you might consult [`references/config/inbounds/vless.md`](references/config/inbounds/vless.md).
3.  **Generate Configuration:** Based on the collected answers, construct the `server.json` or `client.json` file.
4.  **Validate Configuration:**
    > **Action:** Execute `xray -test -c <filename>`.
    > If it fails, analyze the error. **Consult the documentation or examples in `references/` to find the correct syntax** before fixing the file and re-validating.
5.  **Follow-up:** For server creation, ask if they want to generate the matching client config (proceed to Branch C).

### Branch C: Generate Client from Server

This branch is for generating a `client.json` based on a `server.json`.

1.  **Get Server Config:**
    *   If coming from Branch A, use the parameters already gathered.
    *   If the user chose this option initially, ask for the path to the `server.json` file and read it.
2.  **Extract Parameters:** Parse the `server.json` to extract essential parameters.
3.  **Gather Missing Information:** Ask for information not present in the server config (e.g., server address).
4.  **Generate `client.json`:** Construct the client configuration file.
5.  **Validate and Deliver:** Validate the `client.json` and present it to the user.

### Branch D: Generate Server from Client

This branch is for generating a `server.json` based on a `client.json`.

1.  **Get Client Config:** Ask for the path to the `client.json` file and read it.
2.  **Extract Parameters:** Parse the `client.json` to extract parameters.
3.  **Gather Missing Information:** Ask for server-specific details.
    *   If REALITY is used, a new key pair must be generated.
        > **Action:** Execute `xray x25519`. Inform the user that the client's public key will need to be updated.
    *   Ask about optional fallbacks.
        > **Guidance:** If the user asks what a "fallback" is, read and explain the contents of [`references/document/level-1/fallbacks-lv1.md`](references/document/level-1/fallbacks-lv1.md).
4.  **Generate `server.json`:** Construct the server configuration file.
5.  **Validate and Deliver:** Validate the `server.json` and present it to the user.

### Branch E/F: Query References

This branch is for directly helping the user with the documentation.

1.  **If you need for an example (Branch E):**
    > **Action:** List subdirectories in `references/examples/`.
    > Once the user chooses, read the `README.md` and the `config_*.jsonc` files in that directory and present them.
2.  **If you need about a feature (Branch F):**
    > **Action:** Use the `search_files` tool to find the relevant markdown file within `references/document/` or `references/config/`.
    > **Example:** `search_files(path=".roo/skills/hero-xray/references/", regex="fallbacks", file_pattern="*.md")`
    > Read the most relevant file and use its content to answer the user's question.

## 3. Finalization

- Inform the user which files (`server.json`, `client.json`) have been created.
- Delete any temporary files used during the process.
