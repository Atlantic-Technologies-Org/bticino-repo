@isTest
private class Test_ExtendedStringList {
    
    static testMethod void run() { 
        String str_text = '';
        String str_sep = ';';
        ExtendedStringList el = new ExtendedStringList(str_text, str_sep);
        
        String s = el.removeCurrent();
        
        str_text = '1;1;1;1;1';
        el = new ExtendedStringList(str_text, str_sep);
        
        ExtendedStringList.LIST_LIMIT = 1;
        
        System.Assert( el.hasMoreElements() );
        
        s = el.removeCurrent();
        
        el.reset();
        while ( el.hasNext() ) {
            s = el.getNext();
        }
        s = el.getNext();
        ExtendedStringList prova = new ExtendedStringList();
      prova.reset();
      prova.add('stefano');
      prova.size();
      prova.getList(1);
      prova.add('stefano');
      prova.removeCurrent();

    }

}