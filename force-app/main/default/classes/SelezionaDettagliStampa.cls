public class SelezionaDettagliStampa {

    public String                      idAccount{get; set;}
    public Integer                     cont_elCorr{get; set;}
    public String                      nomeElCorr{get; set;} 
    public String                      nomeElCorrTot{get; set;} 
    public List<elenchiCorrelati>      elCorr{get; set;}
    
    public SelezionaDettagliStampa()
    {
        try{
            idAccount = ApexPages.currentPage().getParameters().get('idAccount');
            system.debug('ALB Acc: '+idAccount);
            elCorr = New List <elenchiCorrelati>();
            getElCorr();
        }catch(Exception e)
        {
            SystemMessage.controllerError('SelezionaDettagliStampa', e);
        }
    }
    
    public List<elenchiCorrelati> getElCorr() {
        //elCorr.add(new elenchiCorrelati(false,'Marchi')); //AF - 10.05.2013
        elCorr.add(new elenchiCorrelati(false,'Team Cliente'));
        elCorr.add(new elenchiCorrelati(false,'Impianti'));
        elCorr.add(new elenchiCorrelati(false,'Trattative'));
        elCorr.add(new elenchiCorrelati(false,'Preventivi'));
        elCorr.add(new elenchiCorrelati(false,'Progetti'));
        elCorr.add(new elenchiCorrelati(false,'Progetti come cliente coinvolto'));
        return elCorr;
    }
    
    public PageReference print() {
        try{                               
            // Ricavo gli elenchi correlati selezionati
            if (cont_elCorr == null) cont_elCorr = 0;
            nomeElCorr = '';
            for(elenchiCorrelati elC: elCorr)
            {
                cont_elCorr = cont_elCorr + 1;
                if(elC.flag == true) {
                    if(cont_elCorr == 1)            //AF - 10.05.2013
                        //nomeElCorr = nomeElCorr + '&pMarchi=true';
                        nomeElCorr = nomeElCorr + '&pTeamCli=true';
                    
                    if(cont_elCorr == 2) 
                        //nomeElCorr = nomeElCorr + '&pTeamCli=true';
                        nomeElCorr = nomeElCorr + '&pImpianti=true';
                        
                    if(cont_elCorr == 3)
                        //nomeElCorr = nomeElCorr + '&pImpianti=true';
                        nomeElCorr = nomeElCorr + '&pTrattative=true';
                        
                    if(cont_elCorr == 4)
                        //nomeElCorr = nomeElCorr + '&pTrattative=true';
                        nomeElCorr = nomeElCorr + '&pPreventivi=true';
                        
                    if(cont_elCorr == 5)
                        //nomeElCorr = nomeElCorr + '&pPreventivi=true';
                        nomeElCorr = nomeElCorr + '&pProgetti=true';
                        
                    if(cont_elCorr == 6)
                        //nomeElCorr = nomeElCorr + '&pProgetti=true';
                        nomeElCorr = nomeElCorr + '&pProgCliCoinv=true';
                        
                    //if(cont_elCorr == 7)
                        //nomeElCorr = nomeElCorr + '&pProgCliCoinv=true';                              
                }
            }
            
        } catch(Exception e) {
            return SystemMessage.controllerError('Print', e);
        } 
        
        nomeElCorrTot = nomeElCorr;
        PageReference page = new PageReference('/apex/PrintAccountCompleta?idAccount='+idAccount+'&'+nomeElCorrTot); 
        page.setRedirect(true);
        return page;      
    }
    
    public PageReference cancel() {        
        PageReference page = new PageReference('/'+idAccount);                
        page.setRedirect(true);              
        return page;              
    }
    
    public class elenchiCorrelati {
    
        public Boolean flag {get;set;}
        public String elencoCorrelato {get;set;}
    
        public elenchiCorrelati(Boolean flag,String elencoCorrelato) {
        
            this.flag = flag;
            this.elencoCorrelato = elencoCorrelato;
        
        }
    
    }
}