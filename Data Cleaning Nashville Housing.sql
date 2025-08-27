--Cleaning data in SQL 
select* 
from PortfolioProject..NashvilleHousing
--Standardize Date format

--Populate address data
select PropertyAddress
from PortfolioProject..NashvilleHousing

--self joining the table

select a.ParcelID ,a.PropertyAddress , b.ParcelID,b.PropertyAddress , ISNULL( a.PropertyAddress ,b.PropertyAddress)
from PortfolioProject..NashvilleHousing a
join PortfolioProject..NashvilleHousing b 
on a.ParcelID = b.ParcelID
and a.[UniqueID ]<> b.[UniqueID ]
where a.PropertyAddress is null

update a
set PropertyAddress =  ISNULL( a.PropertyAddress ,b.PropertyAddress)
from PortfolioProject..NashvilleHousing a
join PortfolioProject..NashvilleHousing b 
on a.ParcelID = b.ParcelID
and a.[UniqueID ]<> b.[UniqueID ]
where a.PropertyAddress is null

--Breaking address into individual columns ( Address , City , State)
select PropertyAddress
from PortfolioProject..NashvilleHousing

select 
SUBSTRING (PropertyAddress , 1 , CHARINDEX(',' ,PropertyAddress)-1) as Address
, SUBSTRING(PropertyAddress , CHARINDEX(',',PropertyAddress) +1 , len(PropertyAddress)) as Address
from PortfolioProject..NashvilleHousing



Alter table NashvilleHousing
add PropertySplitAddress nvarchar(255);

update NashvilleHousing
set PropertySplitAddress = SUBSTRING (PropertyAddress , 1 , CHARINDEX(',' ,PropertyAddress)-1)

Alter table NashvilleHousing
add PropertySplitCity nvarchar(255);

update NashvilleHousing
set PropertySplitCity = SUBSTRING(PropertyAddress , CHARINDEX(',',PropertyAddress) +1 , len(PropertyAddress)) 

--separating the Oqwnwer address with parsename 
select 
PARSENAME(Replace(OwnerAddress, ',','.') ,3),
PARSENAME(Replace(OwnerAddress, ',','.') ,2),
PARSENAME(Replace(OwnerAddress, ',','.') ,1)
from PortfolioProject..NashvilleHousing


Alter table NashvilleHousing
add OwnerSplitAddress nvarchar(255);

update NashvilleHousing
set OwnerSplitAddress = PARSENAME(Replace(OwnerAddress, ',','.') ,3)

Alter table NashvilleHousing
add OwnerSplitCity nvarchar(255);

update NashvilleHousing
set OwnerSplitCity = PARSENAME(Replace(OwnerAddress, ',','.') ,2)

Alter table NashvilleHousing
add OwnerSplitState nvarchar(255);

update NashvilleHousing
set OwnerSplitState = PARSENAME(Replace(OwnerAddress, ',','.') ,1)

select* 
from PortfolioProject..NashvilleHousing

---Change Y and N to Yes or NO in Sold as Vecant 

select distinct (SoldAsVacant), count(SoldAsVacant)
from PortfolioProject..NashvilleHousing
group by SoldAsVacant
order by 2

select SoldAsVacant
,case when SoldAsVacant= 'Y' THEN 'Yes'
when SoldAsVacant= 'N'  THEN 'No'
else SoldAsVacant
end
from PortfolioProject..NashvilleHousing

update NashvilleHousing
set SoldAsVacant= case when SoldAsVacant= 'Y' THEN 'Yes'
when SoldAsVacant= 'N'  THEN 'No'
else SoldAsVacant
end

-- Remove Duplicates 
with RowNumCTE AS (
select* ,
         ROW_NUMBER() over (
		 partition by ParcelId,
		              PropertyAddress,
					  SalePrice,
					  SaleDate,
					  LegalReference
					  order by 
					  UniqueID
					  )row_num
from PortfolioProject..NashvilleHousing
)
select*
FROM RowNumCTE
WHERE row_num> 1
--order by PropertyAddress

------------------------------------------------------------------------


--Removing unused columns
select *
from PortfolioProject..NashvilleHousing

alter table PortfolioProject..NashvilleHousing
drop column SaleDate