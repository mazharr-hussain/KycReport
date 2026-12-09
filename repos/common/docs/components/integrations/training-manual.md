# Integrations - training manual

## Goal

Endpoints, purposes and the transmission log.

## Before the course

- A user with the privileges of this feature (see the user guide) and, for record pages, a record of an application that uses it.
- About 5 minutes per page.

## Exercises

1. Open **Servers** (page 120). The servers of the workspace, defined once by the COMMON administrator (release 86): each one is an APEX Remote Server (static ID) with its Web Credential, a type (storage: OCI Object Storage, SharePoint, UCM; integration: Fusion, REST, Outlook) and the type's details, with its state and health. Say in your own words what the page is for, and what you can do on it.
2. Open **Server** (page 121). One server of the workspace (release 86): linked to an APEX Remote Server (release 112: its name and URL are read from it) with its Web Credential and REST Source Catalogs, its type and the type's details - OCI Object Storage: region and namespace; SharePoint and Outlook (Microsoft Graph): the OAuth token URL. Say in your own words what the page is for, and what you can do on it.
3. Open **Integration Purposes** (page 122). Which server (release 86) and REST Data Source serve each business purpose and whether it runs manually or automatically. Say in your own words what the page is for, and what you can do on it.
4. Open **Integration Purpose** (page 123). Maker-checker controlled: saving an approved purpose sends it back for approval. Say in your own words what the page is for, and what you can do on it.
5. Open **Transmission Log** (page 124). Every request to an outside system, from APEX's own web service log: time, URL, method, HTTP status and elapsed time. Say in your own words what the page is for, and what you can do on it.
6. Open **Call** (page 125). One call made through the COMMON call procedure: its purpose, server, record and result. Say in your own words what the page is for, and what you can do on it.

## Check yourself

1. What is Integrations for? (Answer: Endpoints, purposes and the transmission log.)
2. Who may use it? (Answer: see the privileges in the user guide; the data you see is limited by your role.)
3. How does another application start to use it? (Answer: see `app-guide.md`.)
