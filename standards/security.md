# FU-SEC-001 — Security and privacy hygiene

- Never commit API keys, signing credentials, tokens, certificates, or real user data.
- Use platform-appropriate secure storage for secrets that must reside on-device; understand that client-side secrets cannot be made fully secret from a determined device owner.
- Validate trust boundaries and server authorization; hiding UI controls is not authorization.
- Avoid logging credentials, personal data, or sensitive request payloads.
- Request only necessary permissions and explain their purpose.
- Pinning, encryption, obfuscation, and local storage protections must be described accurately; none replaces server-side authorization.
- Keep dependencies maintained and review transitive dependency risk.
- Do not disable TLS validation in production.
