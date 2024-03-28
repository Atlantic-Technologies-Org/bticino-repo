/**
* 	Autore:			Rotatori Riccardo 
*	Data creazione:	16/02/2016
*	Descrizione:	Classe che contiene i metodi invocati dal trigger legato all'oggetto Z_RichiestaCodiceContratto__c
*
*	Classi di test:	Test_Codici_Contratti_Trigger
*
**/
public class Generatore_Codici_Contratto{
    
    //15/11/2016:ABorsani:aggiunto metodo
    public static void preventDelete(List<Z_RichiestaCodiceContratto__c> listOld){
        
        for(Z_RichiestaCodiceContratto__c zcc: listOld)
            if(zcc.Z_TotCodAssegn__c>0)
                zcc.addError('In presenza di codici assegnati, non è possibile effettuare la cancellazione');
    }

    //SLantini::BICSWT-1008 Generazione Codici Contratto
    public static void checkCodiceContrattoValues(List<Z_RichiestaCodiceContratto__c> listNew){
        
        system.debug('listNew::'+listNew);
        system.debug('listNew::'+listNew[0].Z_TipoServizio__c);
        system.debug('listNew::'+listNew[0].Z_TipoContratto__c);
        system.debug('listNew::'+listNew[0].Z_CodiceProdotto__c);
        system.debug('listNew::'+listNew[0].Z_DettServizi__c);

        List<Info_Contratto_PDF__mdt> infoContrattoList = [
                SELECT Z_CodProdotto__c, Id, DeveloperName, Z_Condizioni__c, Z_Footer__c, Z_Header__c,
                        Z_TestoFInale__c, Z_Titolo__c
                FROM Info_Contratto_PDF__mdt
                WHERE  Z_TipoServizio__c = :listNew[0].Z_TipoServizio__c AND
                Z_TipoContratto__c = :listNew[0].Z_TipoContratto__c AND
                (Z_CodProdotto__c = :listNew[0].Z_CodiceProdotto__c OR Z_CodProdotto__c = '') AND
                (Z_DettaglioServizio__c = :listNew[0].Z_DettServizi__c OR Z_DettaglioServizio__c = '')
                ORDER BY Z_CodProdotto__c NULLS LAST, Z_DettaglioServizio__c NULLS LAST
        ];

        if(infoContrattoList.isEmpty()){
            listNew[0].addError(Label.RichiestaCodiceContratto_Errore);
        }

        /*SLantini::BICSWT-1008 Generazione Codici Contratto
        List<Info_Contratto_PDF__mdt> mcss = [select id,Z_TipoContratto__c,Z_TipoServizio__c,Z_DettaglioServizio__c,Z_CodProdotto__c from Info_Contratto_PDF__mdt];

        Boolean tipoContrattoOK = false;
        Boolean tipoServizioOK = false;
        Boolean prodottoOK = false;
        Boolean dettaglioServiziOK = false;

        System.debug('listNew::'+listNew);

        for(Z_RichiestaCodiceContratto__c codiceCreato : listNew){
            //SLantini::BICSWT-1008 Generazione Codici Contratto
            for(Info_Contratto_PDF__mdt mcs : mcss){
                if(mcs.Z_TipoContratto__c == codiceCreato.Z_TipoContratto__c){
                    tipoContrattoOK = true;
                }
                if(mcs.Z_TipoServizio__c == codiceCreato.Z_TipoServizio__c){
                    tipoServizioOK = true;
                }
                if(codiceCreato.Z_DettServizi__c != null && mcs.Z_DettaglioServizio__c == codiceCreato.Z_DettServizi__c){
                    dettaglioServiziOK = true;
                }
                if(codiceCreato.Z_CodiceProdotto__c != null && mcs.Z_CodProdotto__c == codiceCreato.Z_CodiceProdotto__c){
                    prodottoOK = true;
                }
            }

            System.debug('tipoContrattoOK::'+tipoContrattoOK);
            System.debug('tipoServizioOK::'+tipoServizioOK);
            System.debug('dettaglioServiziOK::'+dettaglioServiziOK);
            System.debug('prodottoOK::'+prodottoOK);

            if(!tipoContrattoOK || !tipoServizioOK){
                codiceCreato.addError(Label.RichiestaCodiceContratto_Errore);
            }
            if(codiceCreato.Z_CodiceProdotto__c != null && !prodottoOK){
                codiceCreato.addError(Label.RichiestaCodiceContratto_Errore);
            }
            if(codiceCreato.Z_DettServizi__c != null && !dettaglioServiziOK){
                codiceCreato.addError(Label.RichiestaCodiceContratto_Errore);
            }
        }*/

    }
    //
    
    //Metodo per calcolare il codice numerico successivo
    public static void generaNuoviCodici(List<Z_RichiestaCodiceContratto__c> listNew){
        
        List<String> codeList = new List<String>();
        List<Z_CodiciContratto__c> codicicontList = new List<Z_CodiciContratto__c>();
        
        String tmpCodice;
        
        for(Z_RichiestaCodiceContratto__c rcc: listNew){ //Scorro gli oggetti Z_RichiestaCodiceContratto__c sui quali è scattato il trigger
            
            // Verifico nell'oggetto Z_CodiciContratto__c il codice contratto max generato.
            //EScudo, 28/11/17, changed number to random
            //List<AggregateResult> listCodiciContratto = [SELECT max(Z_Codice__c) codeMax 
            List<Z_CodiciContratto__c> listCodiciContratto	=	[SELECT	Z_Codice__c
                                                             	FROM	Z_CodiciContratto__c 
                                                             	WHERE	Z_TipoContratto__c	= :rcc.Z_TipoContratto__c and 
                                                                		Z_TipoServizio__c	= :rcc.Z_TipoServizio__c and
                                                                		Z_Richiesta__r.Z_TipoVendita__c = :rcc.Z_TipoVendita__c and
                                                                		Z_Richiesta__r.Z_MesiGaranzia__c= :rcc.Z_MesiGaranzia__c];
            Set<String> setCodiciContratto = new Set<String>();
            
            for(Z_CodiciContratto__c codContr: listCodiciContratto){
            	
            	tmpCodice	=	codContr.Z_Codice__c.right(5);
            	
                system.debug('codice già presente: '+ tmpCodice);
                
                if(!setCodiciContratto.contains(tmpCodice))
                    setCodiciContratto.add(tmpCodice);
            }
                                                
            codeList = generaCodice(setCodiciContratto, (Integer)rcc.Z_Quantita__c);    //Lista dei codici generati per il singolo oggetto rcc
            System.debug('***codeList: '+codeList);
                        
            for(String cl: codeList){
                
                //metto gli zeri a sinistra come carattere filler dei 5 caratteri a disposizione per il codice
                String codePaddingZero  = String.valueOf(cl).leftPad(5).replace(' ','0');
                
                String uniqueKey =	rcc.Z_TipoServizio__c+
                					rcc.Z_TipoContratto__c+
                					rcc.Z_TipoVendita__c+
                					formatNumber(rcc.Z_MesiGaranzia__c)+
                					codePaddingZero;
                
                System.debug('Dentro qui, codePaddingZero: '+codePaddingZero);
                System.debug('***Rotatori Z_Codice__c: '+uniqueKey);
                System.debug('***Rotatori Z_Richiesta__c : '+rcc.Id);
                
                //Si procede con l'inserimento del contratto
                Z_CodiciContratto__c codiceCreato = new Z_CodiciContratto__c(	Z_Codice__c			=	uniqueKey,
						                                                        Z_CodiceCodif__c    =	codificaCodiceNumerico(uniqueKey),
						                                                        Z_Richiesta__c      =	rcc.Id,
						                                                        Z_TipoContratto__c  =	rcc.Z_TipoContratto__c,
						                                                        Z_TipoServizio__c   =	rcc.Z_TipoServizio__c);
                
                //10/10/2017:ABorsani: valorizzazione nome per CRM-870:Creazione Campo Codice Contratto che punta alla codifica dei contratti
                codiceCreato.Name = codiceCreato.Z_Codice__c;
                //
                
                System.debug('***Rotatori: codiceCreato'+codiceCreato);

                codicicontList.add(codiceCreato);
                
            } //for(Integer cl
        } //for(Z_RichiestaCodiceContratto__c rcc
        
        System.debug('***Rotatori:codicicontList'+codicicontList);
		insert codicicontList;
		
    }
    
    //25/03/2019:ABorsani:aggiunto per formattazione numero mesi
    public static String formatNumber(decimal value){
    	
		return (value>0 && value<10? '0' : '') + value; 
    }
    //
       
    public static List<String> generaCodice(Set<String> codiciPresenti,Integer codiciDaGenerare){
        
        Set<String> setCodiciContrNotUsed = new Set<String>();
        List<String> CodiciContrattoList = new List<String>();

        while(codiciDaGenerare > 0){
        	
            double randomNumber = math.random();
            
            string codiceNumerico = string.valueOf(randomNumber).mid(2, 5);
            
            if(!codiciPresenti.contains(codiceNumerico) && !setCodiciContrNotUsed.contains(codiceNumerico)){
                setCodiciContrNotUsed.add(codiceNumerico);
                CodiciContrattoList.add(codiceNumerico);
                codiciDaGenerare--;
            }
        }
        
        return CodiciContrattoList;
    }
    
    public static String codificaCodiceNumerico(String codeNumericoToConvertINT){
        
        Map<String,Integer> alfabetoNum = new Map<String,Integer>{'A'=>1,'B'=>2,'C'=>3,'D'=>4,'E'=>5,'F'=>6,'G'=>7,'H'=>8,'I'=>9,
                                                                    'J'=>10,'K'=>11,'L'=>12,'M'=>13,'N'=>14,'O'=>15,'P'=>16,'Q'=>17,
                                                                    'R'=>18,'S'=>19,'T'=>20,'U'=>21,'V'=>22,'W'=>23,'X'=>24,'Y'=>25,'Z'=>26};
                                                                    
        Map<Integer,String> numToAlfabeto = new Map<Integer,String>{1=>'A',2=>'B',3=>'C',4=>'D',5=>'E',6=>'F',7=>'G',8=>'H',9=>'I',
                                                                    10=>'J',11=>'K',12=>'L',13=>'M',14=>'N',15=>'O',16=>'P',17=>'Q',18=>'R',
                                                                    19=>'S',20=>'T',21=>'U',22=>'V',23=>'W',24=>'X',25=>'Y',26=>'Z'};
                                                                    
        System.debug('***Rotatori: codeNumericoToConvertINT:'+ codeNumericoToConvertINT);
        //String codeNumericoToConvert = String.valueOf(codeNumericoToConvertINT);        
        String codiceCodificato     =   '';
        Integer numeroLetteraAlf;
        Integer num;
        String codiceCodifica = '981972';
        Integer numCodiceCodifica;
        Integer g   =   0;
        
        //Variabili Risultato
        Integer resultNumber;
        String  result  =   '';
        System.debug('**Qui_2 codeNumericoToConvertINT : '+codeNumericoToConvertINT);
        
        for(Integer i = 0; i < codeNumericoToConvertINT.length(); i++){
            
            System.debug('**Qui_3_'+i);
            num                 =   Integer.valueof(codeNumericoToConvertINT.substring(i,i+1));
            System.debug('**num '+num);
            codiceCodificato    =   codiceCodificato + String.fromCharArray( new List<integer> {num+65} );
            System.debug('**post_num: '+String.fromCharArray( new List<integer> {num+65} ));
            numeroLetteraAlf    =   alfabetoNum.get(String.fromCharArray( new List<integer> {num+65} ));
            System.debug('**Qui_4_'+i);
            
            if(g>=codiceCodifica.length())
                g=0;
                
            System.debug('**G: '+g);
            System.debug('**Qui_5_'+i);
            numCodiceCodifica   =   Integer.valueof(codiceCodifica.substring(g,g+1));
            g++;
            System.debug('**G: '+g);
            System.debug('**Qui_6_'+i+' numeroLetteraAlf '+numeroLetteraAlf+' numCodiceCodifica '+numCodiceCodifica);
            resultNumber    =   numeroLetteraAlf + numCodiceCodifica;
            System.debug('**Qui_7_'+i);
            result          =   result  +   numToAlfabeto.get(resultNumber);
            System.debug('**Qui_8_'+i);
            System.debug('***Rotatori: result : '+result);
        }
        
        return result;
    }
    
    //09/01/2018:MVitamia:aggiunto metodo
    public static void AggiornaDescrDettaglioServ(List<Z_RichiestaCodiceContratto__c> listNew, Map<Id, Z_RichiestaCodiceContratto__c> MapOld){
    
        Boolean isInsert = (MapOld == null);
        
        //Estrazione valori dai metadata
        Map<String, Dettaglio_Servizi_Contratto__mdt> mapDSC = new Map<String, Dettaglio_Servizi_Contratto__mdt>();
        
        for(Dettaglio_Servizi_Contratto__mdt mrc: [SELECT	Id, DeveloperName, Z_Dettaglio_Servizi__c
                                                   FROM		Dettaglio_Servizi_Contratto__mdt])
            mapDSC.put(mrc.DeveloperName.toLowerCase(), mrc);
       
        //Verifica corrispondenza sulle richieste codice contratto
        String key;
        for(Z_RichiestaCodiceContratto__c rcc : listNew){
        
            key = rcc.Z_DettServizi__c;
            key = String.isNotBlank(key)? key.toLowerCase(): '';
                        
            if(isInsert || rcc.Z_DettServizi__c != mapOld.get(rcc.Id).Z_DettServizi__c)
                rcc.Z_DescServ__c =(mapDSC.containsKey(key)? mapDSC.get(key).Z_Dettaglio_Servizi__c: null);                
        }
    }
}