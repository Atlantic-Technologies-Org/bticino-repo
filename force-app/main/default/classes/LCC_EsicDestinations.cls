/**
*	Autore:			-
*	Data creazione:	-
*	Descrizione:	Controllore per componente Lightning LCC_EsicDestinations
*	Classi di test:	Test_RichiestaReso
*
**/
public without sharing class LCC_EsicDestinations {

	@AuraEnabled
	public static returnClass getRichiestaReso(string resoId){
        
		List<Z_RichiestaReso__c> resoList = [Select	Id, name, Z_Cliente__c, Z_Cliente__r.Z_IDCliente__c, Z_CodiceEsic__c, Z_CodiceDestinazione__c
                                             from	Z_RichiestaReso__c
                                             Where	Id =: resoId];
        
		// Anticipa controlli su JS!!!
		if(resoList.isEmpty())
			return null;
        
		Z_RichiestaReso__c reso = resoList[0];
		if(reso.Z_Cliente__c == null)
			return null;
        
		if(reso.Z_Cliente__r.Z_IDCliente__c == null || reso.Z_Cliente__r.Z_IDCliente__c == '')
			return null;
        
		//Chiamo WS e prendo i codici destinazione esic
        WS_CondizioniCliente.CondizioniClientePort ws = new WS_CondizioniCliente.CondizioniClientePort();
        WS_CondizioniCliente.outputCondizioniCliente[] destinations;
        
        if(!Test.isRunningTest())
            
            destinations = ws.getCondAnagCliente(
                Integer.valueOf(reso.Z_Cliente__r.Z_IDCliente__c.substringBefore('-')), 
                Integer.valueOf(reso.Z_Cliente__r.Z_IDCliente__c.substringAfter('-')),
                null
            );
        
        else{ //for Testing
            
            WS_CondizioniCliente.outputCondizioniCliente occ = new WS_CondizioniCliente.outputCondizioniCliente();
            occ.codiceCliente   = 1234;
            occ.codiceSede      = 1;
            
            destinations = new List<WS_CondizioniCliente.outputCondizioniCliente>{occ};
        }

        String nomeCd = '';
        Set<String> codiciUnivoci = new Set<String>();
        List<String> destinationList = new List<String>();
        System.debug('°°-ES: destinations= ' + destinations);
                        
        for (WS_CondizioniCliente.outputCondizioniCliente dest: destinations) {

            if (dest.codiceCliente != 0) {
                nomeCd=dest.codiceCliente + '-' + dest.codiceSede;
                if (!codiciUnivoci.contains(nomeCd)) {
                    codiciUnivoci.add(nomeCd);
                    destinationList.add(nomeCd);
                }
            }
        }
		// End WS call
		returnClass ret = new returnClass(resoList[0], destinationList);
		return ret;
	}

    @testVisible
    static	String	prefixErrLength	=	'Errore: il codice destinazione supera la lunghezza di (';
    
	@AuraEnabled
	public static String updateDestination(string resoId, string destination){
        
        //07/03/2019:ABorsani:previsto controllo dinamico sulla lunghezza anziché come valore fisso - 23870 - anomalia su resi
        integer destLength	= Z_RichiestaReso__c.Z_CodiceEsic__c.getDescribe().getLength();
        //
        
		system.debug('LCC_EsicDestinations::updateDestination::begin, id reso: '+ resoId +
                     ', codice dest: '+destination+' - destLength '+destLength);
        
		List<Z_RichiestaReso__c> resoList = [Select	Id, name, Z_CodiceEsic__c
                                             from	Z_RichiestaReso__c
                                             Where	Id =: resoId];

		// Anticipa controlli su JS!!!
		if(resoList.isEmpty())
			return 'Errore: la richiesta reso è stata cancellata';
        
		if(destination == null || destination == '')
			return 'Errore: non è stata scelta nessuna destinazione';
        
        //07/03/2019:ABorsani:previsto controllo dinamico sulla lunghezza anziché come valore fisso - 23870 - anomalia su resi
		//if(destination.length() > 10 )
		//return 'Errore: il codice destinazione supera i dieci caratteri';
        if(destination.length() > destLength )
			return prefixErrLength +destLength+ ') caratteri';
        //
        
		Z_RichiestaReso__c reso = resoList[0];
		reso.Z_CodiceEsic__c = destination;
        
		try{
            
			update reso;
			return null;//'Richiesta Reso aggiornata correttamente!';
            
		}catch(exception exc){
			system.debug('LCC_EsicDestinations::updateDestination::Errore Update: '+exc);
			return 'Errore durante l\'aggiornamento della richiesta reso';
		}
	}

	public class returnClass{
        
        @AuraEnabled
        public	Z_RichiestaReso__c	reso			{ get;set; }
        
        @AuraEnabled
        public	List<String>		destinations	{ get;set; }
       
        public returnClass(Z_RichiestaReso__c reso, List<String> destinations){
            
            this.reso = reso;
            this.destinations = destinations;
        }
    }

}