public class CreditScoreService {

    // Simulate a credit score check via external API
    public static Integer getCreditScore(String applicantName) {

        Http http = new Http();
        HttpRequest request = new HttpRequest();

        // Call external API (using numbersapi as mock)
        request.setEndpoint('callout:CreditScoreAPI/random/math');
        request.setMethod('GET');
        request.setTimeout(10000);

        try {
            HttpResponse response = http.send(request);

            if (response.getStatusCode() == 200) {
                // In real world: parse JSON response for credit score
                // Here we simulate by generating score from response length
                Integer simulatedScore = Math.mod(response.getBody().length() * 7, 400) + 400;
                return simulatedScore;
            } else {
                // Default score if API fails
                return 650;
            }

        } catch (Exception e) {
            System.debug('API Error: ' + e.getMessage());
            // Return default score on error
            return 650;
        }
    }

    // Update loan application with fetched credit score
    @future(callout=true)
    public static void updateCreditScore(Id loanId, String applicantName) {

        Integer score = getCreditScore(applicantName);

        Loan_Application__c loan = [
            SELECT Id, Credit_Score__c
            FROM Loan_Application__c
            WHERE Id = :loanId
            LIMIT 1
        ];

        loan.Credit_Score__c = score;
        update loan;
    }
}