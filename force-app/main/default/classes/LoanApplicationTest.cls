@isTest
public class LoanApplicationTest {

    // ── TEST DATA SETUP ──────────────────────────────────────
    @TestSetup
    static void setupData() {
        List<Loan_Application__c> loans = new List<Loan_Application__c>{
            new Loan_Application__c(
                Applicant_Name__c = 'John Doe',
                Loan_Amount__c = 10000,
                Loan_Type__c = 'Personal',
                Duration_Months__c = 12,
                Credit_Score__c = 750,
                Start_Date__c = Date.today()
            ),
            new Loan_Application__c(
                Applicant_Name__c = 'Jane Smith',
                Loan_Amount__c = 50000,
                Loan_Type__c = 'Mortgage',
                Duration_Months__c = 360,
                Credit_Score__c = 650,
                Start_Date__c = Date.today()
            ),
            new Loan_Application__c(
                Applicant_Name__c = 'Bob Johnson',
                Loan_Amount__c = 5000,
                Loan_Type__c = 'Auto',
                Duration_Months__c = 24,
                Credit_Score__c = 550,
                Start_Date__c = Date.today()
            )
        };
        insert loans;
    }

    // ── TEST TRIGGER: AUTO APPROVAL ──────────────────────────
    @isTest
    static void testAutoApproval() {
        Loan_Application__c loan = [
            SELECT Status__c, Interest_Rate__c, Monthly_Payment__c, Due_Date__c
            FROM Loan_Application__c
            WHERE Applicant_Name__c = 'John Doe'
            LIMIT 1
        ];

        System.assertEquals('Approved', loan.Status__c, 'High credit score should be Approved');
        System.assertEquals(8.5, loan.Interest_Rate__c, 'Personal loan should have 8.5% interest');
        System.assertNotEquals(null, loan.Monthly_Payment__c, 'Monthly payment should be calculated');
        System.assertNotEquals(null, loan.Due_Date__c, 'Due date should be set');
    }

    // ── TEST TRIGGER: UNDER REVIEW ───────────────────────────
    @isTest
    static void testUnderReview() {
        Loan_Application__c loan = [
            SELECT Status__c, Interest_Rate__c
            FROM Loan_Application__c
            WHERE Applicant_Name__c = 'Jane Smith'
            LIMIT 1
        ];

        System.assertEquals('Under Review', loan.Status__c, 'Mid credit score should be Under Review');
        System.assertEquals(3.5, loan.Interest_Rate__c, 'Mortgage loan should have 3.5% interest');
    }

    // ── TEST TRIGGER: REJECTION ──────────────────────────────
    @isTest
    static void testRejection() {
        Loan_Application__c loan = [
            SELECT Status__c, Rejection_Reason__c
            FROM Loan_Application__c
            WHERE Applicant_Name__c = 'Bob Johnson'
            LIMIT 1
        ];

        System.assertEquals('Rejected', loan.Status__c, 'Low credit score should be Rejected');
        System.assertNotEquals(null, loan.Rejection_Reason__c, 'Rejection reason should be set');
    }

    // ── TEST BATCH APEX ──────────────────────────────────────
    @isTest
    static void testOverdueBatch() {

        // Step 1: Insert loan with bypass so trigger doesn't interfere
        TriggerBypass.isBypassed = true;
        Loan_Application__c overdueLoan = new Loan_Application__c(
            Applicant_Name__c = 'Overdue Client',
            Loan_Amount__c = 20000,
            Loan_Type__c = 'Business',
            Duration_Months__c = 12,
            Credit_Score__c = 750,
            Status__c = 'Approved',
            Start_Date__c = Date.today().addDays(-400),
            Due_Date__c = Date.today().addDays(-1)
        );
        insert overdueLoan;
        TriggerBypass.isBypassed = false;

        // Step 2: Run batch
        Test.startTest();
            Database.executeBatch(new LoanOverdueBatch(), 200);
        Test.stopTest();

        // Step 3: Check result
        Loan_Application__c result = [
            SELECT Status__c
            FROM Loan_Application__c
            WHERE Applicant_Name__c = 'Overdue Client'
            LIMIT 1
        ];

        System.assertEquals('Overdue', result.Status__c, 'Loan should be marked as Overdue');
    }

    // ── TEST CREDIT SCORE API ────────────────────────────────
    @isTest
    static void testCreditScoreService() {

        Test.setMock(HttpCalloutMock.class, new CreditScoreMock());

        Test.startTest();
            Integer score = CreditScoreService.getCreditScore('Test Applicant');
        Test.stopTest();

        System.assertNotEquals(null, score, 'Credit score should not be null');
        System.assert(score >= 400, 'Credit score should be at least 400');
    }
}