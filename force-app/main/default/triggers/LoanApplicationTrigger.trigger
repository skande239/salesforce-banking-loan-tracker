trigger LoanApplicationTrigger on Loan_Application__c (before insert, before update, after insert) {
// Bypass trigger for batch/system updates
    if (TriggerBypass.isBypassed) return;
    // ── BEFORE INSERT / UPDATE ──────────────────────────────
    if (Trigger.isBefore) {
        for (Loan_Application__c loan : Trigger.new) {

            // Auto set Interest Rate based on Loan Type
            if (loan.Loan_Type__c == 'Personal') {
                loan.Interest_Rate__c = 8.5;
            } else if (loan.Loan_Type__c == 'Mortgage') {
                loan.Interest_Rate__c = 3.5;
            } else if (loan.Loan_Type__c == 'Auto') {
                loan.Interest_Rate__c = 5.0;
            } else if (loan.Loan_Type__c == 'Business') {
                loan.Interest_Rate__c = 6.5;
            }

            // Auto approve or reject based on Credit Score
            if (loan.Credit_Score__c != null) {
                if (loan.Credit_Score__c >= 700) {
                    loan.Status__c = 'Approved';
                    loan.Rejection_Reason__c = null;
                } else if (loan.Credit_Score__c >= 600) {
                    loan.Status__c = 'Under Review';
                    loan.Rejection_Reason__c = 'Credit score requires manual review';
                } else {
                    loan.Status__c = 'Rejected';
                    loan.Rejection_Reason__c = 'Credit score too low (minimum 600 required)';
                }
            }

            // Auto calculate Monthly Payment
            if (loan.Loan_Amount__c != null &&
                loan.Interest_Rate__c != null &&
                loan.Duration_Months__c != null) {

                Decimal monthlyRate = loan.Interest_Rate__c / 100 / 12;
                Decimal duration = loan.Duration_Months__c;
                Decimal principal = loan.Loan_Amount__c;

                if (monthlyRate > 0) {
                    Decimal payment = principal *
                        (monthlyRate * Math.pow((1 + monthlyRate).doubleValue(), duration.doubleValue())) /
                        (Math.pow((1 + monthlyRate).doubleValue(), duration.doubleValue()) - 1);
                    loan.Monthly_Payment__c = payment.setScale(2);
                }
            }

            // Auto set Due Date
            if (loan.Start_Date__c != null && loan.Duration_Months__c != null) {
                loan.Due_Date__c = loan.Start_Date__c.addMonths(
                    Integer.valueOf(loan.Duration_Months__c)
                );
            }
        }
    }

    // ── AFTER INSERT ─────────────────────────────────────────
    if (Trigger.isAfter && Trigger.isInsert) {
        for (Loan_Application__c loan : Trigger.new) {
            if (loan.Credit_Score__c == null) {
                CreditScoreService.updateCreditScore(loan.Id, loan.Applicant_Name__c);
            }
        }
    }
}