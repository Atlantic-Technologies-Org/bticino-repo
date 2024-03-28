/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */

@isTest
private class Test_BCF
{
    private static testMethod void valida()
    {
        Z_Banca_Cliente_Fatturabile__c conto = new Z_Banca_Cliente_Fatturabile__c();

        conto.Z_Account__c = [select Id from Account limit 1].Id;
        conto.Z_IBAN__c = 'IT61D0533661680000030047409';
        
        insert conto;
    
        conto.Z_IBAN__c = 'IT';

        try
        {
            update conto;
        }
        catch(Exception e)
        {}
    }
}