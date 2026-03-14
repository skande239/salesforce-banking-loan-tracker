# 🏦 Salesforce Banking Loan Tracker

A senior-level Salesforce Developer project that demonstrates a complete **Banking Loan Application System** built natively on the Salesforce platform, featuring REST API integration, Batch Apex, Apex Test Classes, and Experience Cloud Portal.

---

## 📌 Project Overview

This project implements a full **Loan Application Tracking System** allowing banking teams and clients to:
- Submit and track loan applications
- Auto-approve or reject based on credit score via REST API
- Automatically flag overdue loans via Batch Apex
- Access a self-service client portal via Experience Cloud

---

## 🏗️ Data Model

```
Loan_Application__c
        │
        │ Master-Detail
        ▼
Loan_Payment__c
```

### Loan_Application__c (Custom Object)
| Field | Type | Description |
|-------|------|-------------|
| Applicant_Name__c | Text | Name of the applicant |
| Loan_Amount__c | Currency | Requested loan amount |
| Loan_Type__c | Picklist | Personal / Mortgage / Auto / Business |
| Status__c | Picklist | Pending / Under Review / Approved / Rejected / Overdue |
| Interest_Rate__c | Percent | Auto-set based on loan type |
| Duration_Months__c | Number | Loan duration in months |
| Monthly_Payment__c | Currency | Auto-calculated monthly payment |
| Credit_Score__c | Number | Fetched via REST API |
| Start_Date__c | Date | Loan start date |
| Due_Date__c | Date | Auto-calculated due date |
| Rejection_Reason__c | Text | Auto-set on rejection |

### Loan_Payment__c (Custom Object)
| Field | Type | Description |
|-------|------|-------------|
| Loan_Application__c | Master-Detail | Links to Loan Application |
| Payment_Amount__c | Currency | Payment amount |
| Payment_Date__c | Date | Payment date |
| Status__c | Picklist | Pending / Paid / Late |
| Notes__c | Text | Payment notes |

---

## ⚙️ Components Built

### 🔷 Apex Classes
- **`CreditScoreService.cls`** — REST API callout to fetch credit score from external service
- **`LoanOverdueBatch.cls`** — Batch Apex that runs daily to flag overdue loans
- **`TriggerBypass.cls`** — Bypass flag to prevent trigger interference during batch processing

### ⚡ Apex Trigger
- **`LoanApplicationTrigger.trigger`** — Auto-sets interest rate, approves/rejects based on credit score, calculates monthly payment and due date

### 🧪 Apex Test Classes
- **`LoanApplicationTest.cls`** — 100% pass rate covering trigger, batch, and API tests
- **`CreditScoreMock.cls`** — Mock HTTP callout for testing REST API integration

### 🌐 Experience Cloud
- **`Loan Tracker Portal`** — Customer self-service portal with loan application form and status tracker

### 🔗 REST API Integration
- **`CreditScoreAPI`** — Named Credential for secure external API authentication

---

## 🚀 How to Deploy

### Prerequisites
- Salesforce CLI installed
- VS Code with Salesforce Extension Pack
- A Salesforce Developer Org

### Steps

```bash
# Clone the repository
git clone https://github.com/skande239/salesforce-banking-loan-tracker.git
cd salesforce-banking-loan-tracker

# Authorize your Salesforce org
sf org login web --alias my-dev-org

# Deploy all metadata
sf project deploy start --source-dir force-app
```

---

## 🧪 Running Tests

```bash
sf apex run test --class-names LoanApplicationTest --target-org my-dev-org
```

Expected result:
```
Pass Rate: 100%
Tests Ran: 5
```

---

## 🧠 Skills Demonstrated

| Skill | Usage |
|-------|-------|
| **REST API Integration** | External credit score service callout |
| **Named Credentials** | Secure API authentication |
| **Batch Apex** | Daily overdue loan processing |
| **Schedulable Apex** | Automated daily batch scheduling |
| **Apex Triggers** | Auto-calculation and status management |
| **Apex Test Classes** | 100% pass rate with mock callouts |
| **Experience Cloud** | Client self-service portal |
| **Screen Flow** | Loan application form in portal |
| **Salesforce DX** | Source-driven development |
| **Git / GitHub** | Version control |

---

## 📊 Business Logic

```
Client submits Loan Application
        ↓
Trigger auto-sets Interest Rate by Loan Type:
  Personal  → 8.5%
  Mortgage  → 3.5%
  Auto      → 5.0%
  Business  → 6.5%
        ↓
REST API fetches Credit Score
        ↓
Credit Score ≥ 700 → Approved ✅
Credit Score ≥ 600 → Under Review ⏳
Credit Score < 600 → Rejected ❌
        ↓
Monthly Payment auto-calculated
        ↓
Batch Apex runs daily:
  Due Date passed → Status = Overdue ⚠️
        ↓
Client tracks status via Experience Cloud Portal 🌐
```

---

## 🌐 Experience Cloud Portal

The portal allows clients to:
- Submit new loan applications via Screen Flow
- Track existing loan application status
- Contact support directly

Portal URL:
```
https://orgfarm-b0fdf2dc68-dev-ed.develop.my.salesforce-sites.com/loans
```

---

## 👨‍💻 Author

Built as a portfolio project to demonstrate senior-level Salesforce Developer skills including REST API integration, Batch Apex, Test Classes, and Experience Cloud.

---

## 📜 License
MIT
