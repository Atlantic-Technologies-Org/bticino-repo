@isTest
private class Test_DecimalUtilities {

    static testMethod void run() {
         String[] vector = new String[]{ '1,1_', '2,2' };
        
        // CASO 1
        System.Assert( DecimalUtilities.getFromVector(vector, 0, 2) == 1.1 );
        
        // CASO 2        
        System.Assert( DecimalUtilities.getFromVector(vector, 1, 2) == 2.2 );
      
        // CASO 3        
        System.Assert( DecimalUtilities.getFromVector(vector, 2, 2) == 2 );
       
    }
}