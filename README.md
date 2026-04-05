# C4 System Design Model Setup

This repository contains a C4 model for a GenAI-based analytics assistant and dashboard-access controller, implemented using Structurizr.

## Prerequisites

- Docker installed on your system.
- Basic knowledge of C4 modeling and Structurizr DSL.

## Setup Instructions

1. Clone or download this repository to your local machine.

2. Create a volume directory in the root of the project:
   ```bash
   mkdir volume
   ```

3. Run the Structurizr local server using Docker:
   ```bash
   docker run -it --rm -p 8080:8080 -v "$PWD"/volume:/usr/local/structurizr structurizr/structurizr local
   ```

4. Open your web browser and navigate to `http://localhost:8080` to view and edit the C4 model.

## Project Structure

- README.md: This file with setup instructions.
- workspace.json: The JSON representation of the C4 model.
- workspace.dsl: The Structurizr DSL file defining the model.
- .structurizr: Internal Structurizr data and index files.

## Usage

- Edit the workspace.dsl file to modify the C4 model.
- The changes will be reflected in the Structurizr web interface.
- Export diagrams or generate documentation as needed.

