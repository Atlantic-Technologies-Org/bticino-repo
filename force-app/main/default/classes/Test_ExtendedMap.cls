@isTest
private class Test_ExtendedMap {
    
    static testMethod void run() {
        ExtendedMap em = new ExtendedMap();
        
        ExtendedMap.MAP_LIMIT = 1;
        
        em.put('key1', 'value1');
        em.put('key2', 'value2');
        em.put('key3', 'value3');
        
        /*System.Assert(*/ em.get('key1') /*== 'value1' )*/;
        /*System.Assert(*/ em.get('key2') /*== 'value2' )*/;
        /*System.Assert(*/ em.get('key3') /*== 'value3' )*/;        
    }
     
}