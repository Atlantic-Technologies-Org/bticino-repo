/**
*	Autore:			Rosa Pepe
*	Data creazione: 25/09/2012
*	Descrizione:	Contiene il metodo che effettua la chiamata al WS degli sconti
*
**/
public class CalloutTrigger_RigheMDNSconto {

	public static List<WS_Sconti_New.outputScontiGGBic> WSResp;

	@future(callout=true)
	public static void WS_Sconto(Id IdTrattativa, set<Id> righe, Boolean isOpty){

		List<Trattativa__c> ListOpty = [Select Name, Ricalcola__c, Cliente__c, Cliente__r.Z_IDCliente__c,Famiglia_Articolo__c, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Z_IDCliente__c, Canale__c,Tipo_Trattativa__c,
											(Select Id,Z_Codice_prodotto__c, SottogruppoFormula__c, Z_Prodotto__r.ProductCode, Z_Prodotto__c, Z_Prodotto__r.Z_Sottogruppo__c,
													Z_Sottogruppo__c, Z_Sottogruppo__r.ProductCode,
													Z_GG_Rif__r.Z_IDCliente__c, Z_Sconto_GG__c
											 From Righe_MDN__r where Id IN:righe)
									  From Trattativa__c
									  Where Id=:IdTrattativa];

		boolean isCalloutExc = false;

        if(!ListOpty.isEmpty())
		{
        	Trattativa__c trattativa= listOpty[0];
        	List<Z_Righe_MDN__c> newRighe = trattativa.Righe_MDN__r;
			String codiceClienteSede;
			integer codiceCliente, codiceSede;
			String[] arrayClienteSede;

			codiceClienteSede = (trattativa.GG_Punto_Vendita__c!=null? trattativa.GG_Punto_Vendita__r.Z_IDCliente__c: trattativa.Cliente__r.Z_IDCliente__c);

			if(codiceClienteSede!=null)
			{
				arrayClienteSede 	= codiceClienteSede.split('-');
				codiceCliente		= Integer.valueOf(arrayClienteSede[0]);
				codiceSede			= Integer.valueOf(arrayClienteSede[1]);
			}
			else
			{
				//12/04/2016:ABorsani: aggiunto per bloccare la chiamata
				codiceCliente		= 0;
				codiceSede			= 0;
			}

			WS_Sconti_New.inputScontiGGBic[] listScontiWS =  new WS_Sconti_New.inputScontiGGBic[newRighe.size()];
			Boolean success = true;
			String errorMsg = '';
			String sourceElement = trattativa.Name ;

			//----------------------------------------------------------
        	//se entro in questo if sto legando alla riga un prodotto con tipo record diverso da Articolo
	        if(trattativa.Famiglia_Articolo__c=='Famiglia' || trattativa.Famiglia_Articolo__c=='Preventivo')
	        {
                //Lista che contiene gli id  di tutti i prodotti coinvolti nel trigger
                List<Id> idProdotti = new List<Id>();
		        for(Z_Righe_MDN__c riga: newRighe)
		        	idProdotti.add(riga.Z_Prodotto__c);

	            //Prodotti delle righe MDN
	            //creo una lista in cui avrò tutti i codici dei prodotti, siccome in trigger.new non riesco
	            //ad avere questa informazione devo fare una query
	            List<Product2> listaCodiceProd = new List<Product2>();
	            Map<Id,String> mapCodiceProd = new Map<Id,String>();

	            for(Product2 prod: [Select Id,ProductCode from Product2 where Id IN:idProdotti])
				{
	            	listaCodiceProd.add(prod);
	            	mapCodiceProd.put(prod.Id,prod.ProductCode);
	            }

	           // listaCodiceProd = [Select Id,ProductCode from Product2 where Id IN:idProdotti ];

	            Map<Id,String>  IdProd_CodProd = new Map<Id,String>();

	            //istanzio la classe del WS
	            WS_Sconti_New.ClientiPort  sc = new WS_Sconti_New.ClientiPort ();

	            //creo la lista degli input, cioè le informazioni che servono al ws per darmi una risposta
	            //WS_Sconti_New.inputScontiGGBic[] listScontiWS;

	            //faccio una distinzione tra SellIn e SellOut  poichè nel sellOut non prendo come codCliente
	            //l'Id del cliente. ma l'id del grossista
	            if(trattativa.Canale__c=='Sell out' )
                {
	            	listScontiWS =  new WS_Sconti_New.inputScontiGGBic[newRighe.size()];
		            Integer i=0;
		            for(Z_Righe_MDN__c r: newRighe){
		            	WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
	            		sconto.codiceCliente =	codiceClienteSede!=null?codiceCliente:0;
	            		sconto.codiceSede    = 	codiceClienteSede!=null?codiceSede:0;
	            	  	sconto.codiceStruttura = r.Z_Prodotto__r.ProductCode;
		            	listScontiWS[i]=sconto;
		            	IdProd_CodProd.put(r.Z_Prodotto__c,r.Z_Prodotto__r.ProductCode);
		            	i++;
		            }
	            }else if(trattativa.Canale__c=='Sell in'){

	            	listScontiWS = new WS_Sconti_New.inputScontiGGBic[listaCodiceProd.size()];
	            	Integer i=0;
	            	for(Product2 p: listaCodiceProd){
		            	WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
	            		sconto.codiceCliente = codiceClienteSede!=null?codiceCliente:0;
	            		sconto.codiceSede    = codiceClienteSede!=null?codiceSede:0;
		            	sconto.codiceStruttura = p.ProductCode;
		            	listScontiWS[i]=sconto;
		            	IdProd_CodProd.put(p.Id,p.ProductCode);
		            	i++;
		            }
	            }
	            if(!Variabilistatiche.uncallWs)
	            	try{
	            		WSResp=sc.getScontiGGBic(listScontiWS);
	            	}catch(Exception e){
	            		isCalloutExc = true;
						success = false;
						errorMsg = e.getMessage() + '\nStack Trace: ' + e.getStackTraceString();
	            	}


	            boolean setScontoNull = false;

	            //creo una mappa in cui per ogni prodotto c'è lo sconto applicato
	            Map<String, Decimal> scontMap = new Map<String, Decimal>();
	           	if(WSResp!=null)
		            for(WS_Sconti_New.outputScontiGGBic curr: WSResp)
		            	if(curr.codiceCliente!=0)
						{
		            		scontMap.put(curr.codiceStruttura, curr.sconto);
							scontMap.put(curr.codiceStruttura+'-1', curr.sc1);
							scontMap.put(curr.codiceStruttura+'-2', curr.sc2);
							scontMap.put(curr.codiceStruttura+'-3', curr.sc3);
		            	}
						else
		            		if(curr.codiceCliente==0 && curr.codiceSede==0 && curr.sconto<0 && (trattativa.Tipo_Trattativa__c=='12' && (curr.sc1 == null || curr.sc2 == null || curr.sc3 == null)))
							{
		            			setScontoNull = true;
		            			break;
		            		}

	            for(Z_Righe_MDN__c riga: newRighe)
				{

					if(!isCalloutExc)
					{
	            		if(!setScontoNull)
						{

	                		riga.Z_Sconto_GG__c = scontMap.get(IdProd_CodProd.get(riga.Z_Prodotto__r.Z_Sottogruppo__c))!=null?scontMap.get(IdProd_CodProd.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)):0;

                            Decimal appo1	=	scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-1');
                            Decimal appo2	=	scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-2');
                            Decimal appo3	=	scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-3');

							if (trattativa.Tipo_Trattativa__c=='12' &&
							(scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-1') == null ||
							 scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-2') == null ||
							 scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-3') == null))
							{
								riga.Z_PrdDisabilitato__c  =  true;
							}
							else
							{
								riga.Z_Sconto_GG__c =	scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c))!=null?scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)):0;
								riga.Z_Sconto1__c	=	scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-1');
								riga.Z_Sconto2__c	=	scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-2');
								riga.Z_Sconto3__c	=	scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)+'-3');
							}
	            		}
						else
						{
							riga.Z_Sconto_GG__c 		= 	null;
							riga.Z_PrdDisabilitato__c	=	true;
						}
	            	}
					else
					{
	            		riga.Z_Sconto_GG__c = null;
						riga.Z_PrdDisabilitato__c	=	true;
					}
				}
			}
			else if(trattativa.Famiglia_Articolo__c=='Articolo')
			{
                Set<Id> setSottoGrp = new Set<Id>();
                        for(Z_Righe_MDN__c riga: newRighe)
                            if(!setSottoGrp.contains(riga.Z_Prodotto__r.Z_Sottogruppo__c))
                                setSottoGrp.add(riga.Z_Prodotto__r.Z_Sottogruppo__c);

                Map<Id, String> mapSottoGrp = new Map<Id, String>();
                        for(Product2 prod: [Select Id,ProductCode
                                            from Product2
                                            where Id IN :setSottoGrp])
                            mapSottoGrp.put(prod.Id, Prod.productCode);

	            Map<Id, String> idProdotti = new Map<Id, String>();
	            for(Z_Righe_MDN__c riga: newRighe){


	                if(!idProdotti.containsKey(riga.Z_Prodotto__r.Z_Sottogruppo__c))
	                    idProdotti.put(riga.Z_Prodotto__r.Z_Sottogruppo__c,riga.SottogruppoFormula__c);

	            }
	            List<Product2> listaCodiceProd = [Select Id,ProductCode from Product2 where Id IN :idProdotti.keySet()];
			    Map<Id,String>  IdProd_CodProd = new Map<Id,String>();

	            //istanzio la classe del WS
	            WS_Sconti_New.ClientiPort  sc = new WS_Sconti_New.ClientiPort ();
	            //WS_Sconti_New.inputScontiGGBic[] listScontiWS;

	            if(trattativa.Canale__c=='Sell out'){

	            	listScontiWS = new WS_Sconti_New.inputScontiGGBic[newRighe.size()];
		            Integer i=0;
		            for(Z_Righe_MDN__c r: newRighe){
		            	WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
	            		sconto.codiceCliente = codiceClienteSede!=null?codiceCliente:0;
	            		sconto.codiceSede    = codiceClienteSede!=null?codiceSede:0;
	            	  	sconto.codiceStruttura = r.SottogruppoFormula__c;
		            	listScontiWS[i]=sconto;
		            	IdProd_CodProd.put(r.Z_Prodotto__r.Z_Sottogruppo__c,r.SottogruppoFormula__c);
		            	i++;
		            }
	            }else if(trattativa.Canale__c=='Sell in'){

	            	listScontiWS =  new WS_Sconti_New.inputScontiGGBic[listaCodiceProd.size()];
	            	Integer i=0;
	            	for(Product2 p: listaCodiceProd){
		            	WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
	            		sconto.codiceCliente = codiceClienteSede!=null?codiceCliente:0;
	            		sconto.codiceSede    = codiceClienteSede!=null?codiceSede:0;
		            	sconto.codiceStruttura = p.ProductCode;
		            	listScontiWS[i]=sconto;
		            	IdProd_CodProd.put(p.Id,p.ProductCode);	//listaCodiceProd contiene i sottogruppi
		            	i++;
		            }
	            }

	            if(!Variabilistatiche.uncallWs)
	            	try{
	            		WSResp=sc.getScontiGGBic(listScontiWS);
						system.debug('LATRAP WSResp ' + WSResp);
	            	}catch(Exception e){
	            		isCalloutExc = true;
						success = false;
						errorMsg = e.getMessage() + '\nStack Trace: ' + e.getStackTraceString();
	            	}

	            boolean setScontoNull = false;

	            //creo una mappa in cui per ogni prodotto c'è lo sconto applicato
	            Map<String, Decimal> scontMap = new Map<String, Decimal>();
	           	if(WSResp!=null)
		            for(WS_Sconti_New.outputScontiGGBic curr: WSResp)
		            	if(curr.codiceCliente!=0)
						{
		            		scontMap.put(curr.codiceStruttura, curr.sconto);
							scontMap.put(curr.codiceStruttura+'-1', curr.sc1);
							scontMap.put(curr.codiceStruttura+'-2', curr.sc2);
							scontMap.put(curr.codiceStruttura+'-3', curr.sc3);
						}
		            	else
		            		if(curr.codiceCliente==0 && curr.codiceSede==0 && curr.sconto<0 && (trattativa.Tipo_Trattativa__c=='12' && (curr.sc1 == null || curr.sc2 == null || curr.sc3 == null)))
							{
		            			setScontoNull = true;
		            			break;
		            		}

	            for(Z_Righe_MDN__c riga: newRighe)
				{
	            	if(!isCalloutExc)
					{
	            		if(!setScontoNull)
						{

	                		riga.Z_Sconto_GG__c = scontMap.get(IdProd_CodProd.get(riga.Z_Prodotto__r.Z_Sottogruppo__c))!=null?scontMap.get(IdProd_CodProd.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)):0;

							if (trattativa.Tipo_Trattativa__c=='12' &&
							(scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)+'-1') == null ||
							 scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)+'-2') == null ||
							 scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)+'-3') == null))
							{
								riga.Z_PrdDisabilitato__c  =  true;//04/08/2016 - Rotatori - Inserito Flag se WS restituisce null
							}
							else
							{
								
								riga.Z_Sconto_GG__c =	scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c))!=null?scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)):0;
								riga.Z_Sconto1__c	=	scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)+'-1');
								riga.Z_Sconto2__c	=	scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)+'-2');
								riga.Z_Sconto3__c	=	scontMap.get(mapSottoGrp.get(riga.Z_Prodotto__r.Z_Sottogruppo__c)+'-3');
							}
	            		}
						else
						{
							riga.Z_Sconto_GG__c 		= 	null;
							riga.Z_PrdDisabilitato__c	=	true;
						}
	            	}
					else
					{
	            		riga.Z_Sconto_GG__c = null;
						riga.Z_PrdDisabilitato__c	=	true;
					}
	            }
	        }
			else
	            System.assert(false,'Canale della trattativa e/o livello gerarchico prodotti non definito correttamente. Verificare e riprovare.');

	   		 VariabiliStatiche.runRecScontistica = true;

	   		 if(isOpty)
	   		 	 VariabiliStatiche.runCopiaGGRif = true;

			CustomLog.logDBresult(success, 'CalloutTrigger_RigheMDNSconto.WS_Sconto (Trigger)', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(WSResp), sourceElement);
			update newRighe;
			if(trattativa.Ricalcola__c){
				trattativa.Ricalcola__c = false;
				update trattativa;
			}

		}
	}
}