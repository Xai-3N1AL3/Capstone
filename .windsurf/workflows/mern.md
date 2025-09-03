---
description: 
auto_execution_mode: 3
---

1. Restate the feature request in your own words.
2. Plan: List which files, components, and functions are needed.
3. Design: Define interfaces, class signatures, and data models.
4. Implement: Write code step by step following these rules:
   - Flutter: ui, viewmodel, services, models (no logic in widgets).
   - MERN: routes, controllers, services, models, utils (controllers never call DB directly).
   - Always use async/await with try/catch error handling.
   - Backend must return JSON { success, data, error }.
   - Frontend must use ApiService for all HTTP calls.
5. Test: Write unit tests (Flutter test for frontend, Jest for backend).
6. Validate: Ensure the code follows the above rules before final output.