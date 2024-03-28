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
private class Test_ExtendedList {

    static testMethod void run() {
        ExtendedList el = new ExtendedList( new List< List<Account> >(), new List<Account>() );
        
        el.reset();
        
        
        ExtendedList.LIST_LIMIT = 10;
        
        List<Account> list_account = new List<Account>();
        for (Integer k = 0; k < ExtendedList.LIST_LIMIT; k++) list_account.add( new Account() );
        
        for (Integer j = 0; j < ExtendedList.LIST_LIMIT - 2; j++) {
                for (Integer i = 0; i < ExtendedList.LIST_LIMIT; i++) el.add(new Account());
        }
        
        el.addAll( list_account );
        el.addAll( list_account.clone() );
        
        el.add(new Account());
        
        el.addAll( list_account.clone() );
        
        el.reset();
        while ( el.hasNext() ) Account a = (Account) el.getNext();
        Account a = (Account) el.getNext();       
        
        el = new ExtendedList( new List< List<Account> >(), new List<Account>() );
        el.addAll( list_account );
        el.add( new Account() );
        el.addAll( list_account );
        
        ExtendedList new_el = new ExtendedList( new List< List<Event> >(), new List<Event>() );
        Event e = [select Id from Event limit 1];
        new_el.add(e);
        //new_el.doUpsert();
     }
}