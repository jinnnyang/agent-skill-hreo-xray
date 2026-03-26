# hero-xray Skill

## Overview

The `hero-xray` skill is a powerful, interactive wizard designed to simplify the creation of configuration files for [Xray-core](https://github.com/XTLS/Xray-core). It guides users through generating valid `server.json` and `client.json` files, leveraging a comprehensive built-in library of official documentation and practical examples.

Whether you are setting up a new server, creating a matching client, or just want to understand a specific feature, this skill provides an intelligent and context-aware assistant.

## Features

- **Interactive Configuration Wizard:** Interactively prompts for necessary parameters to build a configuration from scratch.
- **Client/Server Generation:**
    - Automatically generate a `client.json` from an existing `server.json`.
    - Automatically generate a `server.json` from an existing `client.json`.
- **Built-in Documentation:** Provides on-demand access to the entire Xray-core documentation. The agent can look up and explain concepts like `fallbacks`, `routing`, or specific transport options.
- **Example Library:** Includes a rich collection of ready-to-use configuration examples for various protocols and scenarios (e.g., VLESS+TCP+REALITY, VMess+WebSocket+TLS).
- **Configuration Validation:** Automatically validates the generated configuration files using the `xray` executable to ensure they are syntactically correct.

## When to Use

Use this skill when you need to:

- Create a new Xray server or client configuration without prior knowledge of the JSON structure.
- Quickly generate a matching client for your existing server setup.
- Explore different Xray features and see how they are configured in practice.
- Look up the official documentation for a specific parameter or section.

## Prerequisites

To ensure full functionality, the `xray` executable must be installed and available in your system's `PATH`. The skill uses it to validate configurations and generate key pairs.
