@isTest
private class Test_Product2 {

    /*30/08/2010:ABorsani: spostato da AbilitazioneProdMDN e rinominato per capire cosa sia testato*/ 
   static testmethod void test_Product2_bu_PropagaABILITAZIONI()
   {    
        Product2 pp = new Product2();
        pp.RecordTypeId=Cost.RECORD_TYPE_MACROFAMIGLIA; //padre
        pp.Name='Prodotto Padre Test'; 
        pp.Z_MDN__c='01;03;09';
        pp.IsActive=true;//BICSWITCHON
        
        insert pp;
        
        Product2 p = new Product2();
        p.Z_Macrofamiglia__c=pp.id; 
        p.RecordTypeId=Cost.RECORD_TYPE_SQUADRA; //figlio
        p.Name='Prodotto Figlio Test'; 
        
        insert p;

        pp.IsActive=false;//BICSWITCHON
        pp.Z_MDN__c='01;02;09';         
        update pp;
   }
}