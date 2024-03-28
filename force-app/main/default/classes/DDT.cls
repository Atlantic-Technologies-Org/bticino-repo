/**
*	Autore:			Vladimir Romanov
*	Data creazione:	18/12/2014
*	Descrizione:	Classe che contiene metodi invocati dal trigger omonimo
*
**/
public class DDT {
    
    //set id for contact if the value of Z_Stato_c is changed from any to 'Chiuso'
    // set id for another contact if one of 'righe' is 'Non reintegrabile'
    public static void updContactOnCloseTg(List<Z_DDT__c> triggerDotNew,Map<Id,Z_DDT__c> triggerDotOld){
    	
        List <Z_DDT__c> ddtToUpdReEm = new List<Z_DDT__c>();
        List <Z_DDT__c> ddtToUpdNonR = new List<Z_DDT__c>();

        //create Map of old ddTs and a map of new ddTs, than compare values of Z_Stato__c and verify its change
        for (Z_DDT__c ddt: triggerDotNew){
            if (ddt.Z_Stato__c==Cost.DDT_STAGE_CHIUSO 
                && triggerDotOld.get(ddt.Id).Z_Stato__c!=ddt.Z_Stato__c
               	&& ddt.Z_TipoDDT__c==Cost.DDT_TIPO_UPS)
            {
            	ddtToUpdReEm.add(ddt);
            }
        }

        
        if (!ddtToUpdReEm.isEmpty()){
        	
            DDTCost__c ddtCS = DDTCost__c.getInstance();
            
            //Estrazione destinatario per invio notifica "Reggio Emilia"
            List<Contact> contactListReEm = [Select Id
                              From Contact
                              Where Email=:ddtCS.Z_EmailDestUPS__c and Email != null and Account.Z_IdCliente__c=:Cost.IDClienteBT];
            Id contIdRegEmil =  (!contactListReEm.isEmpty()) ? contactListReEm.get(0).Id : null;

			//Estrazione destinatario per invio notifica "Flag non reintegrabile"
            List<Contact> contactListNonR = [Select Id
                              From Contact
                              Where Email=:ddtCS.Z_EmailNonReint__c and Email != null and Account.Z_IdCliente__c=:Cost.IDClienteBT];
            Id contIdNonR =  (!contactListNonR.isEmpty()) ? contactListNonR.get(0).Id : null;
            
            for (Z_DDT__c ddt: ddtToUpdReEm){
                 
                if (ddt.Z_Destinazione__c==Cost.DESTINAZIONE_REGGIO_EMILIA) {
                    if (contIdRegEmil!=null)
                        ddt.Z_Contatto__c = contIdRegEmil;
                    else
                        ddt.addError('Destinatario (destinazione Reggio Emilia) non esistente. Contattare amministratore.');
                }
                
                if (ddt.Z_TotNonReintegrabile__c>0) {
                    if (contIdNonR!=null)
                        ddt.Z_ContattoNonReint__c = contIdNonR;
                    else
                        ddt.addError('Destinatario (flag non reintegrabile) non esistente. Contattare amministratore.');
                }
                
            } //for (Z_DDT__c ddt:

        } //if (!ddtToUpdReEm.isEmpty())
        
    }
}