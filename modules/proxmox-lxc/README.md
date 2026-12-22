# Proxmox LXC module

Creates one unprivileged, boot-enabled LXC container with static IPv4 networking and an injected SSH public key. The calling root module supplies provider configuration.

Optional inputs: `nesting_enabled` and `keyctl_enabled` (both are required to run Docker in the unprivileged container), `cores` and `description`. All default to leaving the provider's behaviour unchanged, so existing containers show no diff.
