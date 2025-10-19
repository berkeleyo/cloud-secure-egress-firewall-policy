Param(
    [Parameter(Mandatory=$true)][string]$SubscriptionId = "00000000-0000-0000-0000-000000000000",
    [Parameter(Mandatory=$true)][string]$ResourceGroupName = "rg-network-hub",
    [Parameter(Mandatory=$true)][string]$FirewallPolicyName = "fp-egress-hub",
    [Parameter(Mandatory=$true)][string]$RcgName = "rcg-partner-egress",
    [Parameter(Mandatory=$true)][string]$RuleCollectionName = "nrc-partner-egress",
    [Parameter(Mandatory=$true)][int]$Priority = 200,
    [Parameter(Mandatory=$true)][string]$PartnerServiceIp = "203.0.113.10",   # REPLACE
    [Parameter(Mandatory=$true)][int]$PartnerServicePort = 443,             # Example
    [Parameter(Mandatory=$true)][string]$WorkloadUdrRg = "rg-network-spoke",
    [Parameter(Mandatory=$true)][string]$WorkloadUdrName = "udr-spoke-egress",
    [Parameter(Mandatory=$true)][string]$NextHopIp = "198.51.100.4"              # Hub firewall IP
)

#Requires -Modules Az.Accounts, Az.Network, Az.Resources
Set-AzContext -Subscription $SubscriptionId | Out-Null

# Ensure Policy RCG exists
$location = (Get-AzResourceGroup -Name $ResourceGroupName).Location
$null = New-AzFirewallPolicyRuleCollectionGroup -Name $RcgName -FirewallPolicyName $FirewallPolicyName `
    -ResourceGroupName $ResourceGroupName -Priority $Priority -Location $location -ErrorAction SilentlyContinue

# Add Network Rule Collection
$rule = New-AzFirewallPolicyNetworkRule -Name "allow-partner" -Protocol TCP `
    -SourceAddress "*" -DestinationAddress $PartnerServiceIp -DestinationPort $PartnerServicePort

$collection = New-AzFirewallPolicyFilterRuleCollection -Name $RuleCollectionName -Priority 200 `
    -ActionType "Allow" -Rule $rule

Set-AzFirewallPolicyRuleCollectionGroup -Name $RcgName -FirewallPolicyName $FirewallPolicyName `
    -ResourceGroupName $ResourceGroupName -RuleCollection $collection

# UDR default route to firewall
$rt = Get-AzRouteTable -Name $WorkloadUdrName -ResourceGroupName $WorkloadUdrRg -ErrorAction SilentlyContinue
if (-not $rt) {
    $rt = New-AzRouteTable -Name $WorkloadUdrName -ResourceGroupName $WorkloadUdrRg -Location $location
}
$route = Get-AzRouteConfig -Name "default-to-hub-fw" -RouteTable $rt -ErrorAction SilentlyContinue
if ($route) { Remove-AzRouteConfig -Name "default-to-hub-fw" -RouteTable $rt | Out-Null }
Add-AzRouteConfig -Name "default-to-hub-fw" -AddressPrefix "0.0.0.0/0" -NextHopType "VirtualAppliance" -NextHopIpAddress $NextHopIp -RouteTable $rt | Out-Null
Set-AzRouteTable -RouteTable $rt | Out-Null

Write-Host "✅ RCG and UDR configured. Allowlist: $PartnerServiceIp`:$PartnerServicePort"