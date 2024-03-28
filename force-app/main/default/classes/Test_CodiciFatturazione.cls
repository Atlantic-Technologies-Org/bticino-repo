@isTest
public class Test_CodiciFatturazione {

    static testMethod void Test_CodiceFatturazione(){
        
        List<Z_CodiceFatturazione__c> listCodFatt = [select id
                                                    from Z_CodiceFatturazione__c];
        Z_CodiceFatturazione__c codFatt = new Z_CodiceFatturazione__c(Id= listCodFatt[0].Id);
        codFatt.Z_Selezionato__c = true;
        update codFatt;
        
        codFatt.Z_Selezionato__c = false;
        update codFatt;
        
        codFatt.Z_Selezionato__c = true;
        update codFatt;
        
        delete codFatt;
    }

    @testSetup
    static void generateData(){
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
       // TestMethod_Data.createIncidenze(); 
        
        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accInst;
        
        //Creazione cliente finale
        Account accFin = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accFin;
        
        //Creazione ODS da eCommerce
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        insert ods;
        
        //Generazione codice fatturazione
        Z_CodiceFatturazione__c codFatt = new Z_CodiceFatturazione__c(Z_OrdineServizio__c=ods.Id, Z_CodiceDestinazione__c='codDest');
        insert codFatt;
    }
    
}