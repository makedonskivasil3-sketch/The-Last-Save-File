const {chromium}=require('/workspace/.tools/browser/node_modules/playwright');
const original=chromium.launch.bind(chromium);
chromium.launch=(options={})=>original({...options,executablePath:'/usr/bin/chromium',args:[...(options.args||[]),'--no-sandbox']});
