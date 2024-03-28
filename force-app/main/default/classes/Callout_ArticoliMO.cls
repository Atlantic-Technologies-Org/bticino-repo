/**
*   Autore:         Andrea Borsani
*   Data creazione: 28/09/2012
*   Descrizione:    Contiene i metodi asincroni per l'oggetto Z_Articoli_MO__c 
*
*
**/
public class Callout_ArticoliMO {

    //public static List<WS_Sconti.outputScontiGGBic> WSResp;   //19/09/2016 - Rotatori - Modifica per Sviluppo Trattativa VD - Nuovo WS: WS_Sconti_New
    public static List<WS_Sconti_New.outputScontiGGBic> WSResp;
    
    @future(callout=true)
    public static void WS_Sconto(Set<Id> setArtMoId){
        
        List<Z_Articoli_MO__c> listArticoli = [select id, Name, Z_Prodotto__c, Z_Prodotto__r.Z_Sottogruppo__r.ProductCode,
                                                      Trattativa__c, Trattativa__r.Name, Trattativa__r.GG_Punto_Vendita__r.Z_IdCliente__c
                                               from Z_Articoli_MO__c 
                                               where id in :setArtMoId];
        
        //Determino le trattative e i prodotti relativi ai record
        Map<Id,Z_Articoli_MO__c> mapArticoli = new Map<Id,Z_Articoli_MO__c>();
        List<Id> listOpty = new List<Id>();
        Set<Id> setOpty = new Set<Id>();
          
        for(Z_Articoli_MO__c artMo: listArticoli){
        
           mapArticoli.put(artMo.Z_Prodotto__c,artMo);
           
           if(!setOpty.contains(artMo.Trattativa__c)){
                listOpty.add(artMo.Trattativa__c);
                setOpty.add(artMo.Trattativa__c);
            }
        } //for(Z_Articoli_MO__c artMo: listArticoli) 


        system.debug('thissss 2');
        //Sulla base dei nuovi prodotti da inserire nella trattativa ricerco i soli attivi (anche se non abilitati all'MDN)
        Map<Id, Product2> infoProdotto = new Map<Id,Product2>();
        for(List<Product2> p: [Select Id,Z_Sottogruppo__c, Z_Sottogruppo__r.ProductCode
                               From Product2
                               Where Id IN (Select Product2Id 
                                             From PricebookEntry 
                                             Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' and Pricebook2.IsActive=true) and IsActive=true 
                                                    and Product2.IsActive=true and Product2.Id IN :mapArticoli.keySet())
                              ])
            infoProdotto.putAll(p);
        
        Map<Id, String> idSottogruppo = new Map<Id, String>();
        for(Product2 prod: infoProdotto.values())
            if(!idSottogruppo.containsKey(prod.Z_Sottogruppo__c))
                idSottogruppo.put(prod.Z_Sottogruppo__c,prod.Z_Sottogruppo__r.ProductCode);
        
        //28/09/2012:ABorsani: la scontistica viene recuperata da ws

        //WS_Sconti.ClientiPort wsSconti = new WS_Sconti.ClientiPort(); //19/09/2016 - Rotatori - Modifica per Sviluppo Trattativa VD - Nuovo WS: WS_Sconti_New
        WS_Sconti_New.ClientiPort wsSconti = new WS_Sconti_New.ClientiPort();
        
        //Creo la lista degli input, cioè le informazioni che servono al ws per darmi una risposta
        //WS_Sconti.inputScontiGGBic[] listScontiWS =  new WS_Sconti.inputScontiGGBic[listArticoli.size()];//19/09/2016 - Rotatori - Modifica per Sviluppo Trattativa VD - Nuovo WS: WS_Sconti_New
        
        WS_Sconti_New.inputScontiGGBic[] listScontiWS =  new WS_Sconti_New.inputScontiGGBic[listArticoli.size()];
        Boolean success = true;
        String errorMsg = '';
        String sourceElement ='';

        Map<Id,String>  mapIdProd_CodProd = new Map<Id,String>();

        String codiceGG;
        integer i=0;
        for(Z_Articoli_MO__c artMo: listArticoli){
            sourceElement = artMo.Name +'('+artMo.Trattativa__r.Name+') - ';
            //WS_Sconti.inputScontiGGBic sconto = new WS_Sconti.inputScontiGGBic();//19/09/2016 - Rotatori - Modifica per Sviluppo Trattativa VD - Nuovo WS: WS_Sconti_New
            WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
            
            codiceGG = artMo.Trattativa__r.GG_Punto_Vendita__r.Z_IdCliente__c;
            system.debug('$$$  codiceGG '+codiceGG);
            
            sconto.codiceCliente    = codiceGG!=null?Integer.valueOf(codiceGG.split('-').get(0)):0;
            sconto.codiceSede       = codiceGG!=null?Integer.valueOf(codiceGG.split('-').get(1)):0;
            sconto.codiceStruttura  = artMo.Z_Prodotto__r.Z_Sottogruppo__r.ProductCode;
            listScontiWS[i]=sconto;
            mapIdProd_CodProd.put(artMo.Z_Prodotto__r.Z_Sottogruppo__c,sconto.codiceStruttura);
            i++;
        }

        boolean isCalloutExc = false;
        
        if(!Variabilistatiche.uncallWs)
            try{
                //Gestione callout exception
                WSResp= wsSconti.getScontiGGBic(listScontiWS);
                
            }catch(Exception e){
                system.debug('$$$ e '+e);
                success = false;
                errorMsg = e.getMessage() + '\nStack Trace: ' + e.getStackTraceString();
                isCalloutExc = true;
            }
        
        system.debug('$$$ WSResp: '+WSResp);
        boolean setScontoNull = false;
                
        Map<String, Decimal> scontMap = new Map<String, Decimal>();
        if(WSResp!=null)
            //for(WS_Sconti.outputScontiGGBic curr: WSResp) //19/09/2016 - Rotatori - Modifica per Sviluppo Trattativa VD - Nuovo WS: WS_Sconti_New
            for(WS_Sconti_New.outputScontiGGBic curr: WSResp)   
                if(curr.codiceCliente!=0)
                    scontMap.put(curr.codiceStruttura, curr.sconto);
                else
                    if(curr.codiceCliente==0 && curr.codiceSede==0 && curr.sconto<0){
                        
                        setScontoNull = true;
                        break;
                    }
        
        system.debug('$$$ setScontoNull '+setScontoNull);
        
        List<Z_Articoli_MO__c> listToUpd = new List<Z_Articoli_MO__c>();
        Z_Articoli_MO__c tmpArtMo;
        
        for(Z_Articoli_MO__c artMo: listArticoli)
            if(infoProdotto.containsKey(artMo.Z_Prodotto__c)){
                tmpArtMo = new Z_Articoli_MO__c(Id = artMo.Id);
                
                //30/10/2012:ABorsani: lascio a null lo sconto qualora sia stata rilevata un'eccezione di callout
                if(!isCalloutExc){
                    
                    //09/01/2013:ABorsani:qualora su Esic non sono presenti i dati viene restituito un valore negativo, 
                    //pertanto forzo lo sconto a null
                    if(!setScontoNull)
                        tmpArtMo.Z_ScontoGG_App__c = scontMap.get(mapIdProd_CodProd.get(artMo.Z_Prodotto__r.Z_Sottogruppo__c))!=null?scontMap.get(mapIdProd_CodProd.get(artMo.Z_Prodotto__r.Z_Sottogruppo__c)):0;
                    else
                        tmpArtMo.Z_ScontoGG_App__c = null;  
                }
                
                listToUpd.add(tmpArtMo);
                system.debug('$$$ tmpArtMo '+tmpArtMo);
            }

        CustomLog.logDBresult(success, 'Callout_ArticoliMO.WS_Sconto (Trigger)', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(WSResp), sourceElement);

        if(!listToUpd.isEmpty())
            update listToUpd;
        
    }
}