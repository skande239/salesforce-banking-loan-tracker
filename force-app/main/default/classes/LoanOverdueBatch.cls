public class LoanOverdueBatch implements Database.Batchable<sObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Date today = Date.today();
        return Database.getQueryLocator([
            SELECT Id, Status__c, Due_Date__c
            FROM Loan_Application__c
            WHERE Due_Date__c < :today
            AND Status__c IN ('Approved', 'Under Review')
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Loan_Application__c> loans) {
        List<Loan_Application__c> toUpdate = new List<Loan_Application__c>();

        // Bypass trigger so it doesn't reset status
        TriggerBypass.isBypassed = true;

        for (Loan_Application__c loan : loans) {
            loan.Status__c = 'Overdue';
            toUpdate.add(loan);
        }

        if (!toUpdate.isEmpty()) {
            Database.update(toUpdate, false);
        }

        TriggerBypass.isBypassed = false;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('LoanOverdueBatch completed successfully.');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new LoanOverdueBatch(), 200);
    }
}