/*
*	Autore: R.Tocchella
	Descrizione:	Nel caso di MicroSegnalazioni alzo il flag MM di riconoscimento
	
	Modifica: 24/05/2016
	Descrizione:	E' stato aggiunta la gestione del campo Z_TipoVisibRec__c.
					Viene inmpostato il tipo di visibilità per quel documetno. 

*/



trigger SegnalazioneMercato_BI_alza_flag_MM on Z_Segnalazioni_Mercato__c (before insert) {

    //if ( !TriggerUtilities.isDisableForUser() ) {
            
        RecordType r = [select Id from RecordType where developerName  = :Util_Segnalazioni.RECORD_TYPE_MM];
        RecordType r2 = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM_STC];
        RecordType r3 = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM_ASS_STC];
        
         //tipi record segnalazioni preventivo
        RecordType sp = [select Id from RecordType where developerName  = :Util_Segnalazioni.RECORD_TYPE_SP];
        RecordType sp1 = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_SP_ASS_STC];
        
        for (Z_Segnalazioni_Mercato__c lsm : Trigger.new) {
            //Gestisco le Microsegnalazioni
            if(lsm.RecordTypeId == r.Id || lsm.RecordTypeId == r2.Id || lsm.RecordTypeId == r3.Id) {
                lsm.Z_MM_Microsegnalazione__c = true;
                lsm.Z_TipoVisibRec__c = '1';
                lsm.Z_MM_Ordine__c = integer.ValueOf( MDCSetOrder.getMMSMOrder( true ));                      
            }else{
            
		            //Gestisco le Segnalazioni di Preventivo
		            if(lsm.RecordTypeId == sp.Id || lsm.RecordTypeId == sp1.Id) {
		                lsm.Z_TipoVisibRec__c = '1';
		                lsm.Z_MM_Ordine__c = integer.ValueOf( MDCSetOrder.getMMSMOrder( false ));                      
		            }
		            else
		            {
		                lsm.Z_TipoVisibRec__c = '2';
		                lsm.Z_SM_Ordine__c = integer.ValueOf( MDCSetOrder.getMMSMOrder( false ));
		            }
            } 
        }
    //}
}