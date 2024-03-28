/*
 * Autore: Alberto Gugel
 * Data: 08/04/2009
 *
 */
public class StringUtilities
{

    /*
     *   Pad è il metodo aggiunge caratteri di padding a sinistra o destra di una stringa
     *
     *   @param String s: la stringa in input
     *   @param String c: il caratteri di padding
     *   @param Integer size: la grandezza che si vuole che s assuma dopo il padding
     *   @param Boolean left: indica la direzione de padding
     *   @return String: la stringa s dopo il padding
     */
    public static String Pad(String s,String c,Integer size,Boolean left){
     	
		if (s != null){
			
            Integer length = s.length();
            if (length > size)
            	throw new WrongArgumentException('Si sta tendando si eseguire il padding di una stringa di lunghezza maggiore rispetto a quella desiderata dopo l\'operazione');
            String pad = '';
        
        	integer numCycle = size - length;
            for (Integer i = 1; i <= numCycle;i++)
				pad += c;
        
			if(left)
				s = pad + s;
			else
				s += pad;
		}
    
		return s;
	}
 
    //09/11/2010:ABorsani creato metodo per aggiungere gli zeri NON significativi
    public static String formatDecimali(Double dValue)
    {
        /*integer decimalplaces=2;
        String value = dValue.format();
        //system.debug('$$$ value '+value);
        //integer dotIndex = value.indexOf('.');
        integer dotIndex = value.indexOf(',');
        if(dotIndex < 0) {
            //value += '.';
            value += ',';
            for(Integer i=0; i<decimalplaces; i++)
              value += '0'; 
        } 
        else {
            Integer needed = decimalplaces - value.substring(dotIndex+1).length();
            for(Integer i=0; i <needed; i++)
              value += '0';
        }
        
        return value;
        //return value.replace('.', ',');*/
        
        return formatDecimali(2, dValue);
    }
    
    //02/07/2012:ABorsani creato metodo per aggiungere gli zeri NON significativi
    public static String formatDecimali(integer decimalPlaces, Double dValue)
    {
        /*String value = dValue.format();
        
        double dThousand = 1000;
        String sThousand = dThousand.format();
        String decSep = sThousand.indexOf(',')>-1?'.':',';
        
        integer dotIndex = value.indexOf(decSep);
        system.debug('$$$ dotIndex '+dotIndex+' - decSep '+decSep+' - value '+value);
        if(dotIndex < 0) {
        	
        	if(decimalplaces>0)
            	value += decSep;
            
            for(Integer i=0; i<decimalplaces; i++)
              value += '0'; 
        } 
        else{
        	
        	integer numLen = value.length();
        	
        	system.debug('$$$ numLen '+numLen);
        	
        	if(dotIndex+1<numLen){	//Sicuramente dopo il separatore esiste un altro carattere
        		
	            Integer needed = decimalplaces - value.substring(dotIndex+1).length();
	            system.debug('$$$ needed '+needed+' - decimalplaces '+decimalplaces);
	            
	            for(Integer i=0; i <needed; i++)
	              value += '0';
        	}
        }*/

		Decimal decimalValue = (Decimal)dValue;
        
        String value = formatLocalValue(decimalValue.setScale(4), decimalPlaces, decimalSep);
        
       // system.debug('ALB - value: '+value);
        return value;
    }
    
    //29/09/2014:ABorsani: aggiunto metodo
    public static String removeDecimali(String val){
    	
    	double dThousand = 1000;
        String sThousand = dThousand.format();
        String decSep = sThousand.indexOf(',')>-1?'.':',';
        
        integer i= val.indexOf(decSep);
        if(i>-1)
        	val = val.subString(0,i);
        	
        return val;
    }
    
    public static String formatLocalValue(Decimal dec, integer numDecPlaces, String decSeparator){
		
		String sDecFormat	= dec.format();
		integer decSepPos 	= sDecFormat.indexOf(decimalSep);
		
		decSeparator = (decSeparator==null? decimalSep: decSeparator);
		
		String decPlaces = '';
		
		if(decSepPos>-1){
			String sDec 		= String.valueOf(dec.stripTrailingZeros());
			//Extracting decimal places
			decPlaces 	= sDec.subString(sDec.indexOf('.')+1);
			
			boolean applyDecPlacesFormat = (numDecPlaces!=null);
			boolean showDecPlaces = (numDecPlaces!=null && numDecPlaces>0);
			if(showDecPlaces){
				
				integer len = numDecPlaces - decPlaces.length();
				if(len>0) //Adding zeros
					for(integer i=0;i<len;i++)
						decPlaces = decPlaces +'0';
				/*else
					if(len<0)	//Removing exceeding decimal places
							decPlaces = decPlaces.subString(0,decPlaces.length()-(-len));
				*/			
			} //if(showDecPlaces)
			
			//Adding decimal places to integer part
			sDecFormat			= sDecFormat.subString(0,sDecFormat.indexOf(decimalSep))+decSeparator
											+((applyDecPlacesFormat || showDecPlaces)?decPlaces:'');
		}else{
			
			if(numDecPlaces!=null && numDecPlaces>0){
				
				integer len = numDecPlaces - decPlaces.length();
				if(len>0) //Adding zeros
					for(integer i=0;i<len;i++)
						decPlaces = decPlaces +'0';
					
				sDecFormat	= sDecFormat+ decSeparator +decPlaces;
			}	
		}
		
		return sDecFormat;
	}
	
	//03/10/2017:ABorsani:stampa coi separatori personalizzati
	public static String formatValueCustomSep(Decimal dec, integer numDecPlaces, String decSeparator, String myThsndSep){
		
		String sDecFormat	= dec.format();
		integer decSepPos 	= sDecFormat.indexOf(decimalSep);
		
		decSeparator = (decSeparator==null? decimalSep: decSeparator);
		
		String decPlaces = '';
		
		String finalThsndSep = (myThsndSep==null? thousandSep: myThsndSep);
		
		if(decSepPos>-1){
			String sDec 		= String.valueOf(dec.stripTrailingZeros());
			//Extracting decimal places
			decPlaces 	= sDec.subString(sDec.indexOf('.')+1);
			
			boolean applyDecPlacesFormat = (numDecPlaces!=null);
			boolean showDecPlaces = (numDecPlaces!=null && numDecPlaces>0);
			if(showDecPlaces){
				
				integer len = numDecPlaces - decPlaces.length();
				if(len>0) //Adding zeros
					for(integer i=0;i<len;i++)
						decPlaces = decPlaces +'0';
				/*else
					if(len<0)	//Removing exceeding decimal places
							decPlaces = decPlaces.subString(0,decPlaces.length()-(-len));
				*/			
			} //if(showDecPlaces)
			
			//Adding decimal places to integer part
			sDecFormat			= sDecFormat.subString(0,sDecFormat.indexOf(decimalSep)).replace(thousandSep, myThsndSep)
									+decSeparator
											+((applyDecPlacesFormat || showDecPlaces)?decPlaces:'');
		}else{
			
			if(numDecPlaces!=null && numDecPlaces>0){
				
				integer len = numDecPlaces - decPlaces.length();
				if(len>0) //Adding zeros
					for(integer i=0;i<len;i++)
						decPlaces = decPlaces +'0';
					
				sDecFormat	= sDecFormat.replace(thousandSep, myThsndSep)+ decSeparator +decPlaces;
			}	
		}
		
		return sDecFormat;
	}
	
	public static String decimalSep{
		get{
			if(decimalSep==null){
				Decimal dec= 0.1;
				decimalSep = dec.format().subString(1,2);
			}
			
			return decimalSep;
		}
		
		set;
	}
	
	//03/10/2017:ABorsani:aggiunto
	public static String thousandSep{
		get{
			if(thousandSep==null){
				Decimal dec= 1000;
				thousandSep = dec.format().subString(1,2);
			}
			
			return thousandSep;
		}
		
		set;
	}
	
	//03/10/2017:ABorsani:aggiunto per sostituzione null
	public static String removeNull(String value){
		
		return String.isNotBlank(value)? value: '';
	}

/*
    //29/01/2013:ABorsani: converte il contenuto di un file nel formato UTF-8
    public static String getUTF8Body(Blob body){
        
        String hex = EncodingUtil.convertToHex(body);
            
        List<Integer> bodyHex = new List<Integer>();
        integer size = hex.length();
        
        for(Integer i=0;i<size;i+=2)
            bodyHex.add((hexmap.get(hex.substring(i,i+1))*16) +
                        (hexmap.get(hex.substring(i+1,i+2))));
            
        system.debug('$$$ bodyHex '+bodyHex);
        return String.fromCharArray(bodyHex);
    }
  */  
    public static Map<String,integer> hexMap = new Map<String,integer>();
    static {
        hexMap.put('0',0);
        hexMap.put('1',1);
        hexMap.put('2',2);
        hexMap.put('3',3);
        hexMap.put('4',4);
        hexMap.put('5',5);
        hexMap.put('6',6);
        hexMap.put('7',7);
        hexMap.put('8',8);
        hexMap.put('9',9);
        hexMap.put('A',10);
        hexMap.put('B',11);
        hexMap.put('C',12);
        hexMap.put('D',13);
        hexMap.put('E',14);
        hexMap.put('F',15);
        hexMap.put('a',10);
        hexMap.put('b',11);
        hexMap.put('c',12);
        hexMap.put('d',13);
        hexMap.put('e',14);
        hexMap.put('f',15);
    }
}