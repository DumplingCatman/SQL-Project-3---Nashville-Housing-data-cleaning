/*
===================================================
Project: Self-Complexity Data Cleaning
Author: Yiming Yang
Description: Data cleaning of NashvilleHousing dataset
Note: This project is a follow-along for video tut
by AlextheAnalyst from Youtube
===================================================

*/

--SELECT * FROM NashvilleHousing;

--== 1. Standardizing date format
ALTER TABLE NashvilleHousing
ADD SaleDateConverted Date;

UPDATE NashvilleHousing
SET SaleDateConverted = CONVERT(date, SaleDate);

--SELECT SaleDateConverted FROM NashvilleHousing;

--SELECT SaleDate, CONVERT(date, SaleDate)
--FROM NashvilleHousing;            -- checking if conversion is done


--== 2. Populating property address data
--SELECT * FROM NashvilleHousing
--ORDER BY ParcelID;


--SELECT n1.ParcelID, n1.PropertyAddress, n2.ParcelID, n2.PropertyAddress, 
--ISNULL(n1.PropertyAddress, n2.PropertyAddress)
--FROM NashvilleHousing n1
--LEFT JOIN NashvilleHousing n2
--	ON n1.ParcelID = n2.ParcelID AND n1.[UniqueID ] <> n2.[UniqueID ]
--WHERE n1.PropertyAddress IS NULL AND n2.PropertyAddress IS NOT NULL; -- pre-checking the populated values


UPDATE n1
SET n1.PropertyAddress = n2.PropertyAddress
FROM NashvilleHousing n1
LEFT JOIN NashvilleHousing n2
	ON n1.ParcelID = n2.ParcelID AND n1.[UniqueID ] <> n2.[UniqueID ]
WHERE n1.PropertyAddress IS NULL AND n2.PropertyAddress IS NOT NULL;


--== 3. Finding duplicates
WITH CTE AS
(
SELECT *, ROW_NUMBER() OVER(
PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference ORDER BY UniqueID) AS row_num
FROM NashvilleHousing
)
DELETE
FROM CTE
WHERE row_num <> 1; -- deleting identical duplicates


--== 4. Separating address into different columns (address, city, state)

--SELECT PropertyAddress, SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1) AS Address,
--SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)) AS State
--FROM NashvilleHousing;

ALTER TABLE NashvilleHousing
ADD PropertySplitAddress NVARCHAR(255), PropertySplitCity NVARCHAR(255);

UPDATE NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1),
PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress));


--SELECT OwnerAddress FROM NashvilleHousing;


--SELECT 
--PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
--PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
--PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)
--FROM NashvilleHousing;     -- pre-checking the address is separated correctly

ALTER TABLE NashvilleHousing
ADD OwnerSplitAddress NVARCHAR(255), OwnerSplitCity NVARCHAR(255), OwnerSplitState NVARCHAR(255);

UPDATE NashvilleHousing
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1);


--== 5. Change Y and N to Yes and No in SoldAsVacant

--SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
--FROM NashvilleHousing
--GROUP BY SoldAsVacant
--ORDER BY 2;

--SELECT SoldAsVacant,
--CASE 
--	WHEN SoldAsVacant = 'Y' THEN 'Yes'
--	WHEN SoldAsVacant = 'N' THEN 'No'
--	ELSE SoldAsVacant
--	END
--FROM NashvilleHousing;

UPDATE NashvilleHousing
SET SoldAsVacant = 
CASE 
	WHEN SoldAsVacant = 'Y' THEN 'Yes'
	WHEN SoldAsVacant = 'N' THEN 'No'
	ELSE SoldAsVacant
	END;


--== 6. Deleting unnecessary columns
ALTER TABLE NashvilleHousing
DROP COLUMN PropertyAddress, OwnerAddress, TaxDistrict;

ALTER TABLE NashvilleHousing
DROP COLUMN SaleDate;

SELECT * FROM NashvilleHousing;