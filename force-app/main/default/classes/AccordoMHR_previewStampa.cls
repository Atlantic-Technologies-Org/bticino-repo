/**
*	Autore:			Andrea Borsani
*	Data creazione: 28/09/2015
*	Descrizione:	Anteprima della stampa in PDF dell'accordo MHR
*
*	Modifica:
*	Classe di Test: Test_AccordiMHR
**/
public class AccordoMHR_previewStampa {

	public Boolean    		error 		{get; set;}
    public String     		accMHRID 	{get; set;}
	public String     		urlStampa 	{get; set;}
    public Z_AccordoMHR__c 	accMHR 		{get; set;}

    public AccordoMHR_previewStampa(ApexPages.StandardController stdCtrl) {

        error 		= false;
        accMHRID 	= stdCtrl.getId();

        accMHR 		= [Select Id,Name,Z_Stato__c, Z_FirmaAccordo__c,
				                    Z_In_Trattativa__c,
														// Roberto 16/01/2019
														Z_Tipo_Accordo__c
	               		   From Z_AccordoMHR__c
	               	  	Where Id = :accMHRID];

		if( ( ( accMHR.Z_Stato__c <> Util_AccordoMHR.STAGE_Acquisito  &&
			    accMHR.Z_Stato__c <> Util_AccordoMHR.STAGE_AcqNoFirma ) ||
			  !accMHR.Z_FirmaAccordo__c ) && !accMHR.Z_In_Trattativa__c )
			error = true;

        if(error) {
        	systemMessage.messageWarning('Per effettuare la stampa l\'accordo deve essere in stato ' + Util_AccordoMHR.STAGE_Acquisito + ' e deve avere il flag Firma Accordo impostato oppure deve essere In Trattativa');
        	//systemMessage.messageWarning('Attenzione: stampa non permessa perchè Accordo My Home Ready diverso da ' + Util_AccordoMHR.STAGE_Acquisito + ' oppure ');
            urlStampa = '';
        } else
        	urlStampa = '/apex/AccordoMHR_Stampa?id='+accMHR.Id;
    }

}